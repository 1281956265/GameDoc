# 配表、路径与协议

## 第一次填路径

生成配置只依赖 docs。同步时从 docs/Paths.local.json 读取两个工程根目录。服务端协议生成独立读取 server/Paths.local.json。首次执行若找不到本地文件，会从同目录的 Paths.example.json 创建。使用 -WhatIf 预览时只读取已有配置或示例，不写文件。如果目录布局不同，请先复制示例并修改本地路径。默认如下。

**docs/Paths.local.json**

```json
{
  "client": "../client",
  "server": "../server"
}
```

**server/Paths.local.json**

```json
{
  "client": "../client"
}
```

相对路径从各自的脚本目录开始解析。也可以填 `D:/workspace/myproject/games/game1/client` 这样的绝对路径。客户端填含 Assets 的根目录，服务端填含 single-boot 的根目录。移动客户端后，两份文件都要更新。实际路径不进 Git。

## 配置流向

在 docs/Design/DataTables 修改 Excel 与 Defines。表清单、结构、枚举在 Datas 下的双下划线工作簿中，导出组由 luban.conf 管理。旧 Storage 示例的兼容表在 excel。

1. 在 docs 执行 `.\GenerateTables.ps1`。Luban 在 docs/.cache 临时目录完成两次导出，验证主要文件后发布到 docs/Generated。生成失败时可检查上一次已发布目录。
2. 查看 Generated 下的内容。执行 `.\SyncTables.ps1 -WhatIf` 预览改动。
3. 执行 `.\SyncTables.ps1`。按文件内容比较，只复制新增和变化的文件。多出的文件会提示人工复核，避免误删已有代码和 .meta。
4. 返回 server，执行 `.\Build.ps1`，重启开发服。Unity 返回前台后刷新资源。

| docs/Generated 下的目录 | 同步目标 |
| --- | --- |
| client/code | client/Assets/Generated/Config |
| client/json | client/Assets/Generated/Resources/Game1Tables |
| server/code | server/common/src/main/java/cfg |
| server/json | server/common/src/main/resources/json |
| server/excel | server/common/src/main/resources/excel |

Generated 是本机中间产物。原始表、模板和脚本由 docs 管理。两端应一起检查生成代码和配置差异。新增字段类型后确认客户端的 TableRuntime.cs 支持读取。发布给客户端的数据仅放可公开数值。

## 协议流向

在 server/common 的 com.game1.protocol 写带独立编号的 Java 类型，登记到 game1-protocol.xml。在 server 运行 `.\GenerateProtocols.ps1`，会先编译当前源码，再从单服 JAR 导出到 single-boot/target/game1-generated/zfoocs，最后自动同步到 client/Assets/Generated/Protocol。已有最新 JAR 时可加 -SkipBuild。改名、删协议后复核提示的残留文件。

全量 Build.ps1 和 Test.ps1 会同步两端。如只想检查导出的表格，请使用 GenerateTables.ps1。
