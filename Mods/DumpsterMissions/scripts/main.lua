local function log(message, ...)
    print(string.format("[DumpsterMissions] " .. message .. "\n", ...))
end

local scriptDir = assert(debug.getinfo(1, "S").source:match("^@(.*[/\\])"))
local loadConfig, err = loadfile(scriptDir .. "config.lua", "t", {})
local ok, config = false, err
if loadConfig then ok, config = pcall(loadConfig) end
local function integer(value, low, high)
    return type(value) == "number" and value % 1 == 0 and value >= low and value <= high
end
if not ok or type(config) ~= "table" or not integer(config.MinPlayers, 2, 250)
        or not integer(config.ExtraObjectives, 0, 8) then
    log("Disabled: expected MinPlayers (2–250) and ExtraObjectives (0–8) in config.lua.")
    return
end
if config.ExtraObjectives == 0 then return end

local UEHelpers = require("UEHelpers")
local STATE = "/Game/BP/BP_GameState.BP_GameState_C"
-- Cooked user-defined struct member names in Steam build 27058657.
local TASKS = "Tasks_50_34F6085D48A9AA3BFA03E68ABABBE1CB"
local HIDDEN_DATA = "HiddenTasksData_99_335B70D34EDD8BA44B358AB0FA62BFE0"
local HAS_HIDDEN = "HasHiddenTasks_1_36F500F14E5ECB8699EAB2A0A1545500"
local HIDDEN_TASKS = "HiddenTasks_5_BB7D98AF4B425D8EC468E8ACE2DA2743"
local TASK_ID = "TaskTextID_42_092498E241D1BB7CEB3D418D3594B084"
local CHALLENGE = "IsChallenge_31_586CA20242B4737CBDF372B4C5A673D9"
local FINAL = "IsFinalTask_15_C95679794A30BAD8333619BB9AFD9374"
local STATES = "MissionStatesRequired_47_281F2F354D8EAD33644D3E8772BD8AA5"
local SCRIPTED = "ExecuteScriptsOnComplete_17_EB47F4CB4922A91A367B969A3CBA2505"
local round

local function valid(object)
    return object ~= nil and object:IsValid()
end

local function enoughPlayers(state)
    local count = 0
    for i = 1, #state.PlayerArray do
        local player = state.PlayerArray[i]
        if valid(player) and not player.bIsInactive and not player.bOnlySpectator then
            count = count + 1
            if count == config.MinPlayers then return true end
        end
    end
    return false
end

local function taskId(task)
    local id = task[TASK_ID]
    return type(id) == "string" and id or id:ToString()
end

local function contains(tasks, id)
    for i = 1, #tasks do
        if taskId(tasks[i]) == id then return true end
    end
    return false
end

local function reveal(current)
    local state = current.state
    if round ~= current or current.finished or not valid(state) or state.InFinalTasks
            or current.added >= config.ExtraObjectives or not enoughPlayers(state) then return end
    local mission = state.CurrentMission
    local hidden = mission and mission[HIDDEN_DATA]
    if not hidden or not hidden[HAS_HIDDEN] then
        if not current.reportedEmpty then
            log("No authored hidden objectives available in this mission.")
            current.reportedEmpty = true
        end
        return
    end

    -- The native function mutates the mission's arrays; collect IDs before invoking it.
    local candidates = {}
    local tasks, hiddenTasks = mission[TASKS], hidden[HIDDEN_TASKS]
    for i = 1, #hiddenTasks do
        local task = hiddenTasks[i]
        if task[CHALLENGE] and not task[FINAL] and not task[SCRIPTED] and #task[STATES] == 0 then
            local id = taskId(task)
            if id ~= "" and not current.revealed[id] and not contains(tasks, id) then
                candidates[#candidates + 1] = id
            end
        end
    end
    for _, id in ipairs(candidates) do
        if current.added >= config.ExtraObjectives then break end
        if not contains(state.CurrentMission[TASKS], id) then
            state:RevealHiddenTask_Int(id, -1)
            if contains(state.CurrentMission[TASKS], id) then
                current.revealed[id] = true
                current.added = current.added + 1
                log("REVEALED task=%s count=%d/%d", id, current.added, config.ExtraObjectives)
            end
        end
    end
    if #candidates == 0 and not current.reportedEmpty then
        log("No eligible optional hidden objectives available in this mission.")
        current.reportedEmpty = true
    end
end

local function schedule(context)
    local current = round
    if not current or context:get() ~= current.state or current.pending then return end
    current.pending = true
    ExecuteInGameThread(function()
        current.pending = false
        reveal(current)
    end)
end

local function finish(context)
    if round and context:get() == round.state then round.finished = true end
end

local hooksRegistered = false
RegisterInitGameStatePostHook(function(context)
    local mode = context:get()
    local state = mode.GameState
    round = nil
    if not valid(state) or not state:IsA(STATE) or UEHelpers.GetKismetSystemLibrary():IsStandalone(mode) then return end
    round = { state = state, added = 0, revealed = {} }
    if not hooksRegistered then
        RegisterHook(STATE .. ":SetCurrentMissionParameters", schedule)
        RegisterHook(STATE .. ":server_StartGame", schedule)
        RegisterHook(STATE .. ":RaccoonsWinThisLevel", finish)
        RegisterHook(STATE .. ":RaccoonsLoseThisLevel", finish)
        hooksRegistered = true
    end
end)
log("Ready: ExtraObjectives=%d, MinPlayers=%d", config.ExtraObjectives, config.MinPlayers)
