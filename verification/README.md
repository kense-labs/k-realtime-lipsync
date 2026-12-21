# 有限域契约验证

- 实现提交 `53e1a45680224fe069e22aad746b0d51e7701dab`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为音画 RTP 时钟同步（48kHz 音频 / 90kHz 视频）：换算毫秒偏差并依据同步容限判定保持、跳帧或等待。
- [独立判据及枚举](model.k) 生成 15 个观察值，期望为真的有 10 个，为假的有 5 个。
- 输入边界为音视频 RTP 时间戳差、同步容限边界（如 45ms）及超前/滞后动作组合。
- 契约文件 SHA-256 为 `d9517f32cfad6d1781a1110b9405849f01942d11c18d6450db9b089033d14aa2`。

## 结果

```text
states: 29 generated, 15 distinct, 0 left on queue, depth 2
actions (times enabled): Done=14 Evaluate=14
VERDICT: PASS
states: 31 generated, 16 distinct, 0 left on queue, depth 2
actions (times enabled): Done=15 Evaluate=15
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `abs_skew <= max_skew_ms` 改为 `abs_skew < max_skew_ms` 后，第 4 号观察值出现反例。预期 1，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
