# MoonSchemaDiffKit

MoonSchemaDiffKit 是面向 MoonBit 的结构化 Schema 演进分析与兼容性解释基础库。

它比较两个版本的字段定义，识别新增、删除、类型变化和必填性变化，分别判断 backward / forward 兼容性，并输出原因、重命名候选和有序迁移步骤。

```moonbit nocheck
let report = diff(old_schema, new_schema)
println(report.to_json())
for step in report.migration_steps() {
  println(step)
}
```

项目保持后端中立，不读取文件、不绑定 JSON Schema，也不执行数据库迁移。
