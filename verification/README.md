# 有限域契约验证

- 实现提交 `7ee444ccc2ece3d449114683154d8e5beaefc87a`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为监督直接子进程执行时长、标准输出、标准错误和双流合计字节数，超限终止并回收，快照记录读到的字节、时长与退出状态。每轮各读取最多 4096 字节，超限后不保证子进程未产生额外输出。未设置内核 CPU、内存或描述符限额，不隔离后代进程。
- [独立判据及枚举](model.k) 生成 27 个观察值，期望为真的有 8 个，为假的有 19 个。
- 输入边界为真实 K 子进程输出 3 和 2 字节，分别枚举三种单流和合计预算的 27 个组合。按独立边界核对接受条件、失败原因与回收。端到端另测异常退出、持续输出、超时、非法参数及独立重放。
- 契约文件 SHA-256 为 `e3918165dad5ae7286532cc745f8e2566880f809ca988d4322356a9dab4a63eb`。

## 结果

```text
states: 53 generated, 27 distinct, 0 left on queue, depth 2
actions (times enabled): Done=26 Evaluate=26
VERDICT: PASS
states: 55 generated, 28 distinct, 0 left on queue, depth 2
actions (times enabled): Done=27 Evaluate=27
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `a > limits.total_bytes - b` 改为 `a >= limits.total_bytes - b` 后，第 13 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
