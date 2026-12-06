# DumpsterMissions

《[浣熊模拟器 / Dumpster Gang](https://store.steampowered.com/app/2870790)》Steam Windows 版的 UE4SS Lua Mod。与 [DumpsterMultiplayer](https://github.com/azmiao/DumpsterMutiPlayer) 配合使用：联机 Mod 负责建房，本 Mod 只负责对局内的任务。

## 安装

1. 退出游戏。按 [UE4SS v4.0.0 安装文档](https://docs.ue4ss.com/installation-guide.html)安装运行时；已有 UE4SS 时不要覆盖现有配置。
2. 把 `Mods/DumpsterMissions` 复制到房主的 UE4SS `Mods` 目录，在现有 `mods.txt` 添加 `DumpsterMissions : 1`。不要替换原文件。
3. 修改 `Mods/DumpsterMissions/scripts/config.lua` 后重启游戏。5 人以上联机仍需使用 `DumpsterMultiplayer` 的建房流程。

## 对局规则

- 默认实际参赛玩家达到 **6 人**时，尝试提前揭示 **1 个**游戏已有的可选隐藏目标。`MinPlayers` 接受 2–250；`ExtraObjectives` 接受 0–8，`0` 关闭额外揭示，不影响下方的任务数量配置。
- 揭示功能只处理不依赖任务阶段或完成脚本的可选挑战。没有符合条件的目标时保持原样；日志 `REVEALED task=…` 只在目标进入原版任务列表后出现。

针对 Steam 构建 `27058657` 的实验版。建议先用 6 人测试，确认额外挑战在房主和客户端都可见、可完成，并且原版任务与撤离仍可结算。多人实机尚未验证。

### 按人数设置任务完成数量

`RequiredByTask` 默认不改原版数量。把目标的 `TaskTextID` 填入 `config.lua`，按需设置固定数量或多档数量：

```lua
RequiredByTask = {
    ["从日志复制的任务 ID"] = { [1] = 5, [6] = 7, [11] = 9 },
},
```

示例对该任务设置 1–5 人需 5 件、6–10 人需 7 件、11 人及以上需 9 件；如需 16 人再升一档，可另加 `[16]`。档位的键是最低参赛人数（1–250），值是完成所需的总量（正整数），不是额外增加量。只写 `[1]` 就是固定数量；未匹配档位或未配置的任务保持原版。房主开局时选档，不计纯观战和非活跃玩家；本局不随进退房调整。

找任务 ID 时可先设 `LogTaskRequirements = true`，开局后在 `UE4SS.log` 查 `TASK_INFO task=… required=… scope=…`。可配置当前任务、隐藏任务和最终任务，原版数量不为正数的条目不改。实际改值会记录 `TASK_REQUIRED`。此配置不生成更多目标物，也不创建任务；提高数量前先确认该关卡有足够目标物，再测试客户端显示和结算。

## 开发

从仓库根目录运行 `lua tests/missions.lua`（Lua 5.4）。GitHub Actions 在分支推送后打包，在 tag 推送后发布同一次构建的 ZIP。

[MIT 许可证](LICENSE)