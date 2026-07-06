# MoonSchemaDiffKit

MoonSchemaDiffKit 是面向 MoonBit 的结构化 Schema 演进分析、兼容性解释与迁移规划基础库。

它既能比较相邻两个版本，也能审计完整版本链。`Schema::validate` 拒绝重复字段、空标识和非法版本；`audit_evolution` 要求版本严格递增，统计破坏兼容的迁移，并输出带版本前缀的迁移步骤。

```moonbit nocheck
let report = diff(old_schema, new_schema)
println(report.to_json())

let audit = audit_evolution([v1, v2, v3])
println(audit.to_json())
```

项目保持后端中立，不读取文件、不绑定 JSON Schema，也不执行数据库迁移。
