# 资源上限设置接口草案

建议导入名为 `proc_limits`。以下为讨论用伪签名，未承诺 K ABI。

```text
apply_limits(input, options) -> Result
limits_diagnostic(error) -> Diagnostic
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 进程描述与事件，首个夹具使用「为资源上限设置构造最小有效进程描述与事件，调用 apply_limits。对照组覆盖正常退出和超时子进程」 |
| 成功 | 返回进程状态快照，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。禁止重复回收或泄漏描述符 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
