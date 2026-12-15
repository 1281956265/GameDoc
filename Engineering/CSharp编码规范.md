# C# 编码规范

- 纯 C# 框架使用 Game1.Framework 命名空间，业务使用 Game1。类型与公开成员用 PascalCase，私有字段和参数用 camelCase。MonoBehaviour 的文件名、类名要一致。
- 注入配置、事件、日志与传输接口。Game1.Framework.asmdef 禁用引擎引用。框架内部不读取 Resources、不知道玩家类型。
- 异步流程返回 Task，调用处明确处理失败和取消。Unity 事件入口可以触发控制器已封装错误处理的任务。不要在主线程 Wait 或访问未完成的 Result。
- 事件订阅和定时器由创建它的模块释放。需要跨帧更新时显式实现 ITick。
- 日志走 LogManager，输出模块或错误类别。保留必要异常栈，避免记录玩家存档和完整消息。
- 协议生成器的命名保持原样。改变生成类字段时从 Java 或表结构源头修改。
