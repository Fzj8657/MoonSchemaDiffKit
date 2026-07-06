# 与社区项目的差异

Mooncakes 已有 `YumeCross/schema` 与 `mizchi/jsonschema` 等 JSON Schema 验证项目。验证器回答“某份数据是否符合一个 Schema”；MoonSchemaDiffKit 回答“两个 Schema 版本之间发生了什么变化、旧数据与新读写方是否兼容、迁移应先做什么”。

项目不解析 JSON Schema 标准，不执行数据库 DDL，也不宣称自动重命名字段。重命名结果明确标记为候选提示，兼容性结论则由字段类型和 required 规则确定。
