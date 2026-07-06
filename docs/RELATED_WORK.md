# 与社区项目的差异

Mooncakes 已有 `YumeCross/schema` 与 `mizchi/jsonschema` 等 JSON Schema 验证项目。验证器回答“数据是否符合单个 Schema”；MoonSchemaDiffKit 回答“连续版本之间发生了什么、哪次迁移首先破坏兼容、应按什么顺序修复”。

项目不解析 JSON Schema 标准，不执行数据库 DDL，也不宣称自动重命名字段。`RenameHint` 仅作为候选提示，兼容结论由公开规则确定。多版本链审计和带版本迁移步骤是本项目相对单 Schema 验证器的独立价值。
