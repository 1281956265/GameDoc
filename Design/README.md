# 配置与协议生成

唯一参与 Game1 构建的配表目录是本仓库的 DataTables。以服务端原始表为起点，保留旧客户端定义在客户端的 Samples~ 中供比较。原客户端独有的枚举和模板没有直接混入新规则。

| 内容 | 修改位置 |
| --- | --- |
| 表清单、字段、枚举 | DataTables/Datas 下的双下划线工作簿，DataTables/Defines |
| 业务数据 | DataTables/Datas 下的各个子目录 |
| 导出目标与分组 | DataTables/luban.conf |
| 兼容原 Storage 示例的表 | DataTables/excel |
| 消息类与编号 | server/common/src/main/java/com/game1/protocol |
| 消息注册清单 | server/common/src/main/resources/game1-protocol.xml |

在 docs 运行 `.\Build.ps1`。Tools/Luban 来自原服务端项目，Tools/Build 中的脚本运行它并调用本地 zfoo 生成器。

- Java 生成到 `server/common/src/main/java/cfg`，JSON 到 `server/common/src/main/resources/json`。
- Unity 生成到 `client/Assets/Generated/Config` 和 `Generated/Resources/Game1Tables`。TableRuntime.cs 提供当前 cs-simple-json 模板用到的类型。引入新字段类型后要重新验证解析器。
- 协议先导出到 `single-boot/target/game1-generated`，再复制到 Unity 的 `Generated/Protocol`，保留 Unity 元数据。
- 生成目录只放生成文件。新增和修改会覆盖输出。删表、改名或删协议时需检查旧文件和对应 .meta，避免残留。用 Git 检查两端差异。
- 当前示例包含 16 行道具数据。正式玩法确认后可替换。客户端可见的数据不放内部规则、密钥或隐私数据。
