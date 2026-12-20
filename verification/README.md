# 有限域契约验证

- 实现提交 `85c70e6e15f914a864ab860fc55aa85f7ad160da`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为稀疏文件数据区段映射表，按块追踪已分配数据区与隐式零洞，支持打洞与窗口内数据区段聚合查询。
- [独立判据及枚举](model.k) 生成 39 个观察值，期望为真的有 21 个，为假的有 18 个。
- 输入边界为在 16 块文件写入两段数据并打洞后，枚举窗口起点 -1..16 与终点 0..17，核对区段计数与已分配字节和。
- 契约文件 SHA-256 为 `f675e1f2f2d8cde1fe992c657f54bd80a9e7619f2452736368ba1f5093eaa454`。

## 结果

```text
states: 77 generated, 39 distinct, 0 left on queue, depth 2
actions (times enabled): Done=38 Evaluate=38
VERDICT: PASS
states: 79 generated, 40 distinct, 0 left on queue, depth 2
actions (times enabled): Done=39 Evaluate=39
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if start < 0 || end_pos < start || end_pos > sf.size` 改为 `if start < 0 || end_pos <= start || end_pos > sf.size` 后，第 3 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
