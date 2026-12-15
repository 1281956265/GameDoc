# Game1 开发入口

本机的工作区在 `D:\workspace\myproject\games\game1`。下面的命令以这个目录为起点，在 PowerShell 中运行。五个仓库各自维护本地 game1 分支。

## 日常操作

| 要做什么 | 命令 |
| --- | --- |
| 只生成配置，查看两端产物 | `.\docs\GenerateTables.ps1` |
| 预览这次会覆盖哪些文件 | `.\docs\SyncTables.ps1 -WhatIf` |
| 把已生成的配置同步到两端 | `.\docs\SyncTables.ps1` |
| 从 Java 生成协议并自动同步到客户端 | `.\server\GenerateProtocols.ps1` |
| 只编译 Java 服务端 | `.\server\Build.ps1` |
| 前台运行，按 Ctrl+C 结束 | `.\server\Run.ps1` |
| 在后台启动开发服 | `.\server\Run.ps1 -Background` |
| 停止脚本启动的后台服 | `.\server\Run.ps1 -Stop` |
| 全量生成、同步配置、构建服务端并同步协议 | `.\docs\Build.ps1` |
| 全量构建并做跨端测试 | `.\docs\Test.ps1` |
| 复用现有 JAR 测试客户端 | `.\docs\Test.ps1 -SkipBuild` |

**修改表格** 后先生成，再看差异，同步后重建服务端。**修改协议** 后只需运行服务端的 GenerateProtocols。后台服使用独立的 JAR 副本，重新打包后执行 Stop 和 Background 才会加载新版本。

## 首次准备

1. 核对 [路径和配置生成规则](Design/README.md)。当前三个项目是相邻目录，默认相对路径可直接用。每台机器的实际路径保存在各自项目根目录的 Paths.local.json。
2. 通过 Unity Hub 打开本目录下的 client。在 2021.3.15f1 首次导入 UGUI 和 Newtonsoft.Json 后运行 Test.ps1。
3. 通过 server 下的 Run.ps1 启动开发服。Unity 选择 **Game1 → Open Bootstrap**，进入 Play。游客登录可读取同名档案。大厅可以保存文本、读取存档、提交测试分数和刷新排行榜。
4. 仅本机运行。默认端口为 16000。开发服档案和日志在 server/.run，测试使用 docs/.cache/tests 下的独立目录。不要用游客名当作正式账号。

## 找代码

| 仓库 | 本地目录 | 用途 |
| --- | --- | --- |
| MGClient | client | Unity 工程，核心入口为 Assets/Game/Core/GameBootstrap.cs |
| tank-game-server | server | Java 单服、协议定义、启动与协议脚本 |
| GameDoc | docs | 设计、文档、配表和跨端测试 |
| zfoo | ../../frameworks/zfoo | Java 基础框架，4.1.4 加本地定制 |
| zfoo-sdk-csharp-lua-unity-godot | ../../frameworks/zfoo-sdk | 独立 SDK 参考 |

IDEA 导入 `server/Workspace/pom.xml` 可同时查看服务端与本地 zfoo。VS Code 可打开 `docs/Game1.code-workspace`。JDK 21，Java 目标版本 17，Maven 3.9，Luban 需 .NET 8 或更新版本。本机脚本也会尝试使用 IDEA、Rider 自带工具。

[客户端开发指南](Engineering/客户端整体架构.md) · [跨端约定](Engineering/Architecture.md) · [首个玩法的决策清单](Plans/Prototype.md) · [验收记录](QA/Acceptance.md)

玩法待定。客户端的 Samples~/Maze 和服务端的 legacy 供本地参考。Hub 提示当前 Unity 版本存在已知安全问题，正式发布前更新编辑器并重新验收。
