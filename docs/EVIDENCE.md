# 功能证据

- `diff` 识别 Added、Removed、TypeChanged、RequiredChanged。
- `DiffReport` 分别报告 backward、forward 与 full compatibility。
- `Schema::validate` 拒绝空名称、负版本与重复字段。
- `audit_evolution` 验证有序版本链、统计破坏迁移并输出版本化步骤。
- 15 项测试覆盖单次差异、无效输入、安全版本链和破坏版本链。
- `cmd/bench` 构造 5,000 字段 Schema，稳定产生 6 项变化。

```bash
moon fmt --check
moon check --target all
moon test --target wasm
moon test --target wasm-gc
moon run cmd/main --target js
moon run cmd/bench --target js
```
