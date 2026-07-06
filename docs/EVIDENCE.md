# 功能证据

- `diff`：识别 Added、Removed、TypeChanged、RequiredChanged。
- `DiffReport`：分别报告 backward、forward 与 full compatibility。
- `RenameHint`：同类型、同必填性的删除/新增字段形成 80 分候选。
- `migration_steps`：输出回填、停止读取、值转换和重命名建议。
- 8 项测试覆盖四类变化、两个兼容方向、重命名提示和空差异。
- `cmd/bench` 构造 5,000 字段 Schema，稳定产生 6 项变化。

```bash
moon fmt --check
moon check --target all
moon test --target wasm
moon test --target wasm-gc
moon run cmd/main --target js
moon run cmd/bench --target js
```
