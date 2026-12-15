# 通用框架与开发约定

## 从 Unity 进入 Java

场景中的 `GameBootstrap` 创建 ClientRuntime 和 GameView。PlayerController 统一处理登录、读写档案和排行。NetworkManager 负责连接、失联通知及空闲心跳，GameSession 适配 zfoo TCP。详见[客户端整体架构](客户端整体架构.md)。

`Game1Application` 用 Spring 上下文显式注册网络组件和 Game1Controller。它绑定回环地址，读取 game1-protocol.xml。没有扫描原坦克服的 Controller。框架分支关闭的默认 Router 由应用显式提供。新入口直接加载 Luban，旧示例所需的 Router、StorageManager 和 StorageContext 只在原包内装配。

`Game1Controller` 负责取当前连接的玩家 ID、调用存储层并返回结果。每条连接只有一次游客登录。读写请求不传目标玩家 ID。ProfileStore 在同一进程内串行写入，先生成临时文件，再原子替换快照并确认。每份存档最多 4096 个 UTF-8 字节。存档版本冲突时先读取再决定如何合并。

## 传输约定

4 字节大端长度后跟 zfoo 消息及无附件标志。长度不含头部。单连接一次只发出一个等待回复的请求，心跳没有回复。连接或请求等待上限 5 秒，超时关闭连接。若玩法需要推送、实时多人同步或并发 RPC，再引入消息分流与请求关联。

| 编号 | 消息 | 说明 |
| --- | --- | --- |
| 102 | Heartbeat | 空闲保活 |
| 8101 | GuestLoginRequest | 本地游客名，允许字母、数字、下划线与连字符，1 至 20 个字符 |
| 8102 | ReadProfileRequest | 读取当前玩家 |
| 8103 | SaveProfileRequest | 提交版本号与文本，成功后版本加一 |
| 8104 | SubmitScoreRequest | 开发分数 0 至 1000000，保留最高值 |
| 8105 | LeaderboardRequest | 前 20 名，排除零分，分数相同时按玩家 ID 升序 |
| 8106 | ProfileResponse | 玩家 ID、名字、存档、版本、最佳成绩和道具表行数 |
| 8107、8108 | LeaderboardResponse、RankEntry | 列表与榜单行 |
| 8109 | FailureResponse | 可展示的业务错误 |

## 新增一个业务功能

1. 在 Plans 写下玩家操作、状态变化、失败条件、验收例子。列明哪些数据需要跨设备保留。
2. 策划数值放到 Design。网络消息放入 server/common 的 com.game1.protocol。Java 类型用独立编号并登记在 game1-protocol.xml。
3. 在 server/single-boot 的 com.game1 中实现处理逻辑。规则独立成类，避免把业务判断堆在网络入口。
4. 在 client/Assets/Game 下按功能建目录，通用工具放 Framework。只在确实有两个以上调用场景时再提取共享代码。
5. 补充客户端 Tests/Smoke.cs 或独立规则测试。运行 Test.ps1，检查 Unity 两次进入 Play、断线、重登和旧存档。
6. 跨仓库改动在相应 game1 分支分别提交，并在 QA 中登记验证结果和对应变更。

正式接入在线业务前，需要认证、由服务端计算奖励与有效成绩、持久化迁移、备份与版本兼容。当前文件存储只适用于单进程开发。
