# 有限域契约验证

- 实现提交 `c5a60e9dc28f860016a602b63241bb289dd0fd38`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为7z 签名头 (37 7A BC AF 27 1C) 校验、下一头偏移边界检查与安全条目路径解包（严格阻断 ../ 与绝对路径穿越）。
- [独立判据及枚举](model.k) 生成 32 个观察值，期望为真的有 1 个，为假的有 31 个。
- 输入边界为覆盖 7z 魔数、版本、安全路径、../ 穿越路径、绝对路径与载荷越界共 32 组样本。
- 契约文件 SHA-256 为 `a4bf10d51737d6cb46123a78981522168da3acd7b24e93f345451fd2d2340899`。

## 结果

```text
states: 63 generated, 32 distinct, 0 left on queue, depth 2
actions (times enabled): Done=31 Evaluate=31
VERDICT: PASS
states: 65 generated, 33 distinct, 0 left on queue, depth 2
actions (times enabled): Done=32 Evaluate=32
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if !archive_sevenzip_core::is_safe_rel_path(entry_path) {` 改为 `if !archive_sevenzip_core::is_safe_rel_path(entry_path) && false {` 后，第 23 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
