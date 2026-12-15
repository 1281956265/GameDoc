# Game1 开发入口

本地验证版 · 2026-12-15 · 玩法待定

先用 Unity 的 Bootstrap 场景验证连通性。已有游客资料、存档和开发用排行榜。游戏题材、画风、核心操作和经济系统都留给第一轮原型决定。

## 第一次运行

在 PowerShell 进入 `D:\workspace\myproject\games\game1\docs`。这里是 GameDoc 仓库。每个命令都从脚本自身所在位置找工程，不用配置全局 Maven 仓库。

```powershell
.\Test.ps1
.\Run.ps1 -Background
```

1. 看到 `PASS write` 和 `PASS restart` 后，确认服务提示监听本机 16000。运行中再次执行启动命令会显示现有进程。
2. Unity Hub 只选择 `D:\workspace\myproject\games\game1\client`。在 Unity 2021.3.15f1 打开 **Game1 → Open Bootstrap**，点击 Play。
3. 按 **Connect as guest**。用同一个名字会读回同一份本机开发档案。输入任意短文本，按 **Save**。改动文本后按 **Reload** 还原。
4. 输入测试分数，按 **Submit**，查看 **Refresh top 20**。只保留最高分。窗口较小时往下滚动。
5. 点击 **Disconnect** 断开连接。退出 Play 后可用 `.\Run.ps1 -Stop` 停掉脚本启动的后台服。

## 常用命令

| 命令 | 作用 |
| --- | --- |
| `.\Build.ps1` | 由 Luban 生成两端配置，编译本地 zfoo、公共模块和单服，导出 C# 协议 |
| `.\Run.ps1` | 前台启动，Ctrl+C 退出。已有 JAR 时直接运行 |
| `.\Run.ps1 -Background` | 用单独的 JAR 副本在后台运行，便于后续打包 |
| `.\Run.ps1 -Stop` | 只停止脚本记录并核对过的本项目后台进程 |
| `.\Test.ps1` | 重建后运行跨语言联调和重启恢复测试 |
| `.\Test.ps1 -SkipBuild` | 使用已打包的服务端，重编 C# 并联调 |

改完配置或 Java 后先退出 Play，再依次运行 Stop、Build、Background。后台服不会自动热更新。调试用档案位于 `.run/players.json`，运行日志在 `.run/server.out` 和 `.run/server.err`。测试用档案在 `.cache/tests` 下按次隔离，两个目录均不进 Git。

## 目录和分支

| 仓库 | 相对本目录的位置 | 分工 |
| --- | --- | --- |
| GameDoc | `.` | 设计、工作区、原始表和工具 |
| MGClient | `../client` | Unity 工程，Game 为游戏层，Framework 为通用层 |
| tank-game-server | `../server` | com.game1 服务和网络消息 |
| zfoo | `../../../frameworks/zfoo` | 基础框架，本次基线 4.1.4 |
| zfoo SDK | `../../../frameworks/zfoo-sdk` | 网络示例，独立参考 |

五个仓库均使用本地 `game1` 分支。可用 VS Code 打开 `Game1.code-workspace`，也可在 IDEA 导入当前目录的 `pom.xml`。保留上述相对位置。版本控制和提交在各仓库分别进行。

## 环境和边界

- 实测 JDK 21，Java 目标版本 17，Maven 3.9，.NET 10 运行 Luban 的 .NET 8 程序。优先查找 PATH 上的 Maven 和 dotnet，找不到时使用本机 IDEA、Rider 自带工具。首次构建需要下载依赖。
- 编辑器位置不同可传 `.\Test.ps1 -EditorData '路径/Editor/Data'`。Unity Hub 已提示 2021.3.15f1 有已知安全问题，出包前升级并重新验收。
- 只做本机联调。游客名不带身份认证，分数由测试面板输入，存档是单进程文件快照。不要用于公网或真实账号。
- 当前不依赖 MongoDB、ZooKeeper、广告插件或迷宫资源。

## 继续开发

[首个原型的决策清单](Plans/Prototype.md) · [架构与开发规范](Engineering/Architecture.md) · [配置与协议](Design/README.md) · [验收记录](QA/Acceptance.md)

原空白策划稿、通用绘图模板和旧笔记放在 Archive。新需求从 Plans 开始，避免把示例内容当成游戏需求。
