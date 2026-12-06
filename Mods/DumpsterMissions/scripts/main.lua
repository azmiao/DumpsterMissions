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
local requiredByTask = config.RequiredByTask
if requiredByTask == nil then requiredByTask = {} end
if type(requiredByTask) ~= "table"
        or (config.LogTaskRequirements ~= nil and type(config.LogTaskRequirements) ~= "boolean") then
    log("Disabled: expected a RequiredByTask table and a boolean LogTaskRequirements.")
    return
end
local function validRequirements()
    for id, tiers in pairs(requiredByTask) do
        if type(id) ~= "string" or id == "" or type(tiers) ~= "table" or next(tiers) == nil then return false end
        for minimum, required in pairs(tiers) do
            if not integer(minimum, 1, 250) or not integer(required, 1, 2147483647) then return false end
        end
    end
    return true
end
if not validRequirements() then
    log("Disabled: RequiredByTask needs TaskTextIDs mapped to non-empty tiers with integer thresholds (1–250) and counts (1–2147483647).")
    return
end
local inspectRequirements = next(requiredByTask) ~= nil or config.LogTaskRequirements
if config.ExtraObjectives == 0 and not inspectRequirements then return end

local UEHelpers = require("UEHelpers")
local STATE = "/Game/BP/BP_GameState.BP_GameState_C"
-- Cooked user-defined struct member names in Steam build 27058657.
local TASKS = "Tasks_50_34F6085D48A9AA3BFA03E68ABABBE1CB"
local HIDDEN_DATA = "HiddenTasksData_99_335B70D34EDD8BA44B358AB0FA62BFE0"
local HAS_HIDDEN = "HasHiddenTasks_1_36F500F14E5ECB8699EAB2A0A1545500"
local HIDDEN_TASKS = "HiddenTasks_5_BB7D98AF4B425D8EC468E8ACE2DA2743"
local FINAL_DATA = "FinalTasksData_49_A058415443B4C981F409A3B6748E7025"
local FINAL_TASKS = "FinalTasks_13_814F99DC458C86B2EFABFE93057B3DBA"
local TASK_ID = "TaskTextID_42_092498E241D1BB7CEB3D418D3594B084"
local REQUIRED = "Required_3_3F4058C4432C3D279475F0A76FCE5592"
local CHALLENGE = "IsChallenge_31_586CA20242B4737CBDF372B4C5A673D9"
local FINAL = "IsFinalTask_15_C95679794A30BAD8333619BB9AFD9374"
local STATES = "MissionStatesRequired_47_281F2F354D8EAD33644D3E8772BD8AA5"
local SCRIPTED = "ExecuteScriptsOnComplete_17_EB47F4CB4922A91A367B969A3CBA2505"
local round

local function valid(object)
    return object ~= nil and object:IsValid()
end

local function playerCount(state)
    local count = 0
    for i = 1, #state.PlayerArray do
        local player = state.PlayerArray[i]
        if valid(player) and not player.bIsInactive and not player.bOnlySpectator then
            count = count + 1
        end
    end
    return count
end

local function taskId(task)
    local id = task[TASK_ID]
    return type(id) == "string" and id or id:ToString()
end

local function updateTaskArray(tasks, scope, players, report)
    local changed = false
    for i = 1, #tasks do
        local task = tasks[i]
        local id = taskId(task)
        local tiers = requiredByTask[id]
        if tiers or report then
            local required = task[REQUIRED]
            if tiers and required > 0 then
                local threshold, target = 0, required
                for minimum, amount in pairs(tiers) do
                    if minimum <= players and minimum > threshold then
                        threshold, target = minimum, amount
                    end
                end
                if target ~= required then
                    task[REQUIRED] = target
                    changed = true
                    log("TASK_REQUIRED task=%s required=%d->%d players=%d", id, required, target, players)
                    required = target
                end
            end
            if report and id ~= "" then log("TASK_INFO task=%s required=%d scope=%s", id, required, scope) end
        end
    end
    return changed
end

local function updateRequirements(current, mission)
    local players = current.players
    local report = config.LogTaskRequirements and not current.reportedRequirements
    local changed = updateTaskArray(mission[TASKS], "visible", players, report)
    local hidden = mission[HIDDEN_DATA]
    if hidden then
        changed = updateTaskArray(hidden[HIDDEN_TASKS], "hidden", players, report) or changed
    end
    local final = mission[FINAL_DATA]
    if final then
        changed = updateTaskArray(final[FINAL_TASKS], "final", players, report) or changed
    end
    if report then current.reportedRequirements = true end
    if changed then
        -- Lua's nested writes don't invoke the Blueprint RepNotify on the listen server.
        current.state:OnRep_CurrentMission()
        current.state:ForceNetUpdate()
    end
end

local function contains(tasks, id)
    for i = 1, #tasks do
        if taskId(tasks[i]) == id then return true end
    end
    return false
end

local function reveal(current, mission)
    local state = current.state
    local hidden = mission[HIDDEN_DATA]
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

local function update(current)
    local state = current.state
    if round ~= current or current.finished or not valid(state) then return end
    local mission = state.CurrentMission
    if not mission then return end
    if current.players then updateRequirements(current, mission) end
    if not state.InFinalTasks and current.added < config.ExtraObjectives and playerCount(state) >= config.MinPlayers then
        reveal(current, mission)
    end
end

local function schedule(context, starting)
    local current = round
    if not current or context:get() ~= current.state or current.finished then return end
    if starting and inspectRequirements and not current.players then current.players = playerCount(current.state) end
    if current.pending then return end
    current.pending = true
    ExecuteInGameThread(function()
        current.pending = false
        update(current)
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
        RegisterHook(STATE .. ":SetCurrentMissionParameters", function(stateContext) schedule(stateContext, false) end)
        RegisterHook(STATE .. ":server_StartGame", function(stateContext) schedule(stateContext, true) end)
        RegisterHook(STATE .. ":RaccoonsWinThisLevel", finish)
        RegisterHook(STATE .. ":RaccoonsLoseThisLevel", finish)
        hooksRegistered = true
    end
end)
log("Ready: ExtraObjectives=%d, MinPlayers=%d", config.ExtraObjectives, config.MinPlayers)
