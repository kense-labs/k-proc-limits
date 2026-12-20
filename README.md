# k-proc-limits

K0131 · 资源上限设置 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

监督直接子进程执行时长、标准输出、标准错误和双流合计字节数，超限终止并回收，快照记录读到的字节、时长与退出状态。每轮各读取最多 4096 字节，超限后不保证子进程未产生额外输出。未设置内核 CPU、内存或描述符限额，不隔离后代进程。

## 架构与安装

公开接口与实现位于 [`proc_limits.k`](proc_limits.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import proc_limits;`：

```sh
k add kense-labs/k-proc-limits --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](proc_limits.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：真实 K 子进程输出 3 和 2 字节，分别枚举三种单流和合计预算的 27 个组合。按独立边界核对接受条件、失败原因与回收。端到端另测异常退出、持续输出、超时、非法参数及独立重放。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
