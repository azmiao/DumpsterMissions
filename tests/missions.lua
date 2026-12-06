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
local requiredField = "Required_3_3F4058C4432C3D279475F0A76FCE5592"
local hiddenTasksField = "HiddenTasks_5_BB7D98AF4B425D8EC468E8ACE2DA2743"
local finalField = "FinalTasksData_49_A058415443B4C981F409A3B6748E7025"
local finalTasksField = "FinalTasks_13_814F99DC458C86B2EFABFE93057B3DBA"
local function task(id, options)
    options = options or {}
    return {
        [taskId] = { ToString = function() return id end },
        [requiredField] = options.count or 3,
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
    local final = { task("escape", { final = true, count = 2 }) }
    state.netUpdates = 0
    state.ForceNetUpdate = function(self) self.netUpdates = self.netUpdates + 1 end
    state.CurrentMission = {
        [visibleField] = tasks,
        [hiddenField] = {
            HasHiddenTasks_1_36F500F14E5ECB8699EAB2A0A1545500 = true,
            [hiddenTasksField] = hidden,
        },
        [finalField] = { [finalTasksField] = final },
    }
    -- The native HUD snapshots the required count when its task list is rebuilt.
    state.OnRep_CurrentMission = function(self)
        self.displayedRequired = self.CurrentMission[visibleField][1][requiredField]
    end
    state:OnRep_CurrentMission()
    state.RevealHiddenTask_Int = function(_, id, index)
        assert(index == -1, "native lookup should select by ID")
        if id == "unavailable" then return end
        for i, entry in ipairs(hidden) do
            if entry[taskId]:ToString() == id then
                -- Match the engine's value-copy of a revealed struct.
                local copy = {}
                for key, value in pairs(table.remove(hidden, i)) do copy[key] = value end
                tasks[#tasks + 1] = copy
                return
            end
        end
        error("not an authored task: " .. id)
    end
    return tasks, hidden, final
end

local game = boot()
local state = game.newRound(6)
local tasks = setup(state)
state.PlayerArray[6].bIsInactive = true
game.emit("SetCurrentMissionParameters", state)
game.drain()
assert(#tasks == 1, "five active players must not trigger the six-player rule")
state.PlayerArray[6].bIsInactive = false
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

local counts = boot([[return {
    MinPlayers = 20, ExtraObjectives = 0, LogTaskRequirements = true,
    RequiredByTask = {
        ["already-visible"] = { [6] = 5, [11] = 9 },
        ["bonus-1"] = { [1] = 2 },
        ["non-counting"] = { [1] = 4 },
        escape = { [1] = 1 },
    },
}]])
for _, case in ipairs({ {5, 3}, {6, 5}, {10, 5}, {11, 9}, {15, 9}, {16, 9} }) do
    local players, required = case[1], case[2]
    state = counts.newRound(players + 3)
    state.PlayerArray[players + 1].bOnlySpectator = true
    state.PlayerArray[players + 2].bIsInactive = true
    state.PlayerArray[players + 3].destroyed = true
    local visible, hidden, final = setup(state)
    visible[2] = task("non-counting", { count = 0 })
    visible[3] = task("not-configured")
    counts.emit("SetCurrentMissionParameters", state)
    counts.drain()
    assert(visible[1][requiredField] == 3 and hidden[7][requiredField] == 3, "pre-start setup keeps original counts")
    counts.emit("SetCurrentMissionParameters", state)
    counts.emit("server_StartGame", state)
    counts.drain()
    assert(visible[1][requiredField] == required, ("wrong tier for %d active players"):format(players))
    assert(state.displayedRequired == required, ("HUD shows the old requirement for %d active players"):format(players))
    assert(visible[2][requiredField] == 0 and visible[3][requiredField] == 3, "non-counting and unconfigured tasks keep their counts")
    assert(#visible == 3 and hidden[7][requiredField] == 2 and final[1][requiredField] == 1,
        "hidden and final counts can be set independently of extra reveals and their player threshold")
    state.PlayerArray = {}
    counts.emit("server_StartGame", state)
    counts.drain()
    assert(visible[1][requiredField] == required and state.netUpdates == 1,
        "repeat start events must not re-tier tasks or publish unchanged counts")
    local replacement = setup(state)
    counts.emit("SetCurrentMissionParameters", state)
    counts.drain()
    assert(replacement[1][requiredField] == required and state.netUpdates == 1,
        "replacement mission data uses the same start-of-round tier")
    assert(state.displayedRequired == required, "HUD must refresh after mission data is replaced")
end
local sawId = false
for _, line in ipairs(counts.log) do
    if line:find("TASK_INFO task=escape required=1 scope=final", 1, true) then sawId = true end
end
assert(sawId, "discovery logs include the original task's configurable ID")

local together = boot([[return { MinPlayers = 5, ExtraObjectives = 1,
    RequiredByTask = { ["bonus-1"] = { [6] = 8 } }
}]])
state = together.newRound(6)
tasks = setup(state)
together.emit("server_StartGame", state)
together.drain()
assert(#tasks == 2 and tasks[2][requiredField] == 8, "the original reveal must copy the scaled hidden count")

state = together.newRound(6)
tasks = setup(state)
together.emit("SetCurrentMissionParameters", state)
together.drain()
assert(#tasks == 2 and tasks[2][requiredField] == 3, "the existing pre-start reveal remains available")
together.emit("server_StartGame", state)
together.drain()
assert(#tasks == 2 and tasks[2][requiredField] == 8, "start scales previously revealed tasks without revealing them again")

state = together.newRound(6)
tasks = setup(state)
together.emit("server_StartGame", state)
together.emit("RaccoonsLoseThisLevel", state)
together.drain()
assert(#tasks == 1 and state.netUpdates == 0, "settlement must discard pending count and reveal work")

local badTier = boot([[return { MinPlayers = 5, ExtraObjectives = 1,
    RequiredByTask = { ["bonus-1"] = { [0] = 2 } }
}]])
assert(not badTier.init and badTier.log[1]:find("Disabled", 1, true), "invalid task tiers are rejected")

local disabled = boot("return { MinPlayers = 5, ExtraObjectives = 0 }")
assert(not disabled.init, "zero extra objectives leaves the game untouched")
local invalid = boot("return { MinPlayers = 5, ExtraObjectives = -1 }")
assert(not invalid.init and invalid.log[1]:find("Disabled", 1, true), "negative counts are rejected")
print("Objective reveal, task counts, player tiers and round lifecycle: PASS")
