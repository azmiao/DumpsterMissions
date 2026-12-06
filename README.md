# DumpsterMissions

《[浣熊模拟器 / Dumpster Gang](https://store.steampowered.com/app/2870790)》Steam Windows 版的 UE4SS Lua Mod。与 [DumpsterMultiplayer](https://github.com/azmiao/DumpsterMutiPlayer) 配合使用：联机 Mod 负责建房，本 Mod 只负责对局内的任务。

## 安装

1. 退出游戏。按 [UE4SS v4.0.0 安装文档](https://docs.ue4ss.com/installation-guide.html)安装运行时；已有 UE4SS 时不要覆盖现有配置。
2. 把 `Mods/DumpsterMissions` 复制到房主的 UE4SS `Mods` 目录，在现有 `mods.txt` 添加 `DumpsterMissions : 1`。不要替换原文件。
3. 修改 `Mods/DumpsterMissions/scripts/config.lua` 后重启游戏。5 人以上联机仍需使用 `DumpsterMultiplayer` 的建房流程。

## 对局规则

- 默认实际参赛玩家达到 **5 人**时，尝试提前揭示 **1 个**游戏已有的可选隐藏目标。`MinPlayers` 接受 2–250；`ExtraObjectives` 接受 0–8，`0` 保持原版。
- 只揭示不依赖任务阶段或完成脚本的可选挑战，不改变主线通关条件，不创建新地图或凭空添加道具。关卡没有符合条件的目标时保持原样；日志 `REVEALED task=…` 只在目标进入原版任务列表后出现。

针对 Steam 构建 `27058657` 的实验版。建议先用 5 人测试，确认额外挑战在房主和客户端都可见、可完成，并且原版任务与撤离仍可结算。多人实机尚未验证。

## 开发

从仓库根目录运行 `lua tests/missions.lua`（Lua 5.4）。GitHub Actions 在分支推送后打包，在 tag 推送后发布同一次构建的 ZIP。

[MIT 许可证](LICENSE)