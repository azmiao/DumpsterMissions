return {
    -- 提前揭示隐藏目标所需的最低实际参赛人数（含房主）。
    MinPlayers = 5,
    -- 每局最多提前揭示几个游戏已有的可选隐藏目标。
    ExtraObjectives = 1,
    -- 每个 TaskTextID 独立分档：[最低参赛人数] = 完成所需的总数量。
    -- 选择已达到的最高档；没达到任何档位或未列出的任务保持原版。
    RequiredByTask = {
        -- ["实际任务的 TaskTextID"] = { [1] = 5, [6] = 7, [12] = 9 },
    },
    -- 设为 true 可在 UE4SS.log 中查看本局任务 ID 和完成数量。
    LogTaskRequirements = false,
}
