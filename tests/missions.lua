local function ref(value)
    return { get = function() return value end }
end

local function boot(config)
    local game = { events = {}, pending = {}, log = {} }
    local stateClass = "/Game/BP/BP_GameState.BP_GameState_C"
    game.emit = function(name, object) game.events[name](ref(object)) end
    game.drain = function()
        while #game.pending > 0 do table.remove(game.pending, 1)() end
    end
    local function UObject(properties)
        properties.IsValid = function(self) return not self.destroyed end
        return properties
    end
    game.object = UObject
    game.newRound = function(count, standalone)
        local state = UObject({ PlayerArray = {}, IsA = function(_, name) return name == stateClass end })
        for i = 1, count do state.PlayerArray[i] = UObject({}) end
        game.init(ref({ GameState = state, standalone = standalone }))
        return state
    end
    local env = setmetatable({
        loadfile = config and function() return load(config, "@test-config.lua", "t", {}) end or loadfile,
        require = function(name)
            assert(name == "UEHelpers")
            return { GetKismetSystemLibrary = function()
                return { IsStandalone = function(_, mode) return mode.standalone end }
            end }
        end,
        RegisterInitGameStatePostHook = function(fn) game.init = fn end,
        RegisterHook = function(path, fn) game.events[path:match(":([^:]+)$")] = fn end,
        ExecuteInGameThread = function(fn) game.pending[#game.pending + 1] = fn end,
        print = function(message) game.log[#game.log + 1] = message end,
    }, { __index = _G })
    assert(loadfile("Mods/DumpsterMissions/scripts/main.lua", "t", env))()
    return game
end

local taskId = "TaskTextID_42_092498E241D1BB7CEB3D418D3594B084"
local visibleField = "Tasks_50_34F6085D48A9AA3BFA03E68ABABBE1CB"
local hiddenField = "HiddenTasksData_99_335B70D34EDD8BA44B358AB0FA62BFE0"
local function task(id, options)
    options = options or {}
    return {
        [taskId] = { ToString = function() return id end },
        IsChallenge_31_586CA20242B4737CBDF372B4C5A673D9 = not options.required,
        IsFinalTask_15_C95679794A30BAD8333619BB9AFD9374 = options.final,
        MissionStatesRequired_47_281F2F354D8EAD33644D3E8772BD8AA5 = options.states or {},
        ExecuteScriptsOnComplete_17_EB47F4CB4922A91A367B969A3CBA2505 = options.script,
    }
end

local function setup(state)
    local tasks, hidden = { task("already-visible") }, {
        task("mandatory", { required = true }), task("final", { final = true }),
        task("script", { script = true }), task("blocked", { states = { 1 } }),
        task("already-visible"), task("unavailable"), task("bonus-1"), task("bonus-2"),
    }
    state.CurrentMission = {
        [visibleField] = tasks,
        [hiddenField] = {
            HasHiddenTasks_1_36F500F14E5ECB8699EAB2A0A1545500 = true,
            HiddenTasks_5_BB7D98AF4B425D8EC468E8ACE2DA2743 = hidden,
        },
    }
    state.RevealHiddenTask_Int = function(_, id, index)
        assert(index == -1, "native lookup should select by ID")
        if id == "unavailable" then return end
        for i, entry in ipairs(hidden) do
            if entry[taskId]:ToString() == id then
                tasks[#tasks + 1] = table.remove(hidden, i)
                return
            end
        end
        error("not an authored task: " .. id)
    end
    return tasks
end

local game = boot()
local state = game.newRound(5)
local tasks = setup(state)
state.PlayerArray[5].bIsInactive = true
game.emit("SetCurrentMissionParameters", state)
game.drain()
assert(#tasks == 1, "an inactive player must not trigger the five-player rule")
state.PlayerArray[5].bIsInactive = false
game.emit("server_StartGame", state)
game.emit("SetCurrentMissionParameters", state)
game.drain()
assert(#tasks == 2 and tasks[2][taskId]:ToString() == "bonus-1", "only a successful, eligible reveal uses the configured budget")
game.emit("SetCurrentMissionParameters", state)
game.drain()
assert(#tasks == 2, "mission updates must not repeatedly add objectives")

state = game.newRound(6)
tasks = setup(state)
game.emit("SetCurrentMissionParameters", state)
game.emit("RaccoonsWinThisLevel", state)
game.drain()
assert(#tasks == 1, "a queued reveal must not run after settlement")

state = game.newRound(6)
tasks = setup(state)
game.emit("server_StartGame", state)
local offline = game.newRound(6, true)
local offlineTasks = setup(offline)
game.emit("server_StartGame", offline)
game.drain()
assert(#tasks == 1 and #offlineTasks == 1, "travel cancels stale work and offline rounds remain unchanged")

local several = boot("return { MinPlayers = 5, ExtraObjectives = 2 }")
state = several.newRound(5)
tasks = setup(state)
several.emit("server_StartGame", state)
several.drain()
assert(#tasks == 3 and tasks[3][taskId]:ToString() == "bonus-2", "native array removal must not skip the next eligible task")

local disabled = boot("return { MinPlayers = 5, ExtraObjectives = 0 }")
assert(not disabled.init, "zero extra objectives leaves the game untouched")
local invalid = boot("return { MinPlayers = 5, ExtraObjectives = -1 }")
assert(not invalid.init and invalid.log[1]:find("Disabled", 1, true), "negative counts are rejected")
print("Objective eligibility, native reveal, budget and travel: PASS")
