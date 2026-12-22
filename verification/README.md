# 有限域契约验证

- 实现提交 `dac6e0cfce61f3c2979484f88be751c93c6c7fb5`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为CommonMark 子集渲染器，支持 1..6 级标题 (#)、无序列表 (- )、围栏代码块 (```) 与 HTML 转义，拒绝未闭合代码块。
- [独立判据及枚举](model.k) 生成 29 个观察值，期望为真的有 19 个，为假的有 10 个。
- 输入边界为覆盖标题级别 1..7、列表项、闭合/未闭合围栏代码块与 HTML 特殊字符转义共 32 组样本。
- 契约文件 SHA-256 为 `dc012db2e4ad229d2e19c9e5274a9837386bad1d641ffa9d3226a6c8638a113b`。

## 结果

```text
states: 57 generated, 29 distinct, 0 left on queue, depth 2
actions (times enabled): Done=28 Evaluate=28
VERDICT: PASS
states: 59 generated, 30 distinct, 0 left on queue, depth 2
actions (times enabled): Done=29 Evaluate=29
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if unclosed {` 改为 `if unclosed && false {` 后，第 2 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
