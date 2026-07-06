# MoonSchemaDiffKit：面向 MoonBit 的结构化 Schema 演进分析与兼容性解释基础库

## 一、基本信息

项目名称：MoonSchemaDiffKit：面向 MoonBit 的结构化 Schema 演进分析与兼容性解释基础库  
参赛者：范梓筠  
联系方式：13538925254  
GitHub 仓库：https://github.com/Fzj8657/MoonSchemaDiffKit  
GitLink 仓库：https://www.gitlink.org.cn/fzj789/MoonSchemaDiffKit  
项目方向：MoonBit 基础生态库 / Schema 演进 / 兼容性分析  
是否为移植项目：否

## 二、项目简介

MoonSchemaDiffKit 比较两个结构化 Schema 版本，识别字段新增、删除、类型变化和必填性变化，分别判断向后与向前兼容性，并输出原因、重命名候选和迁移步骤。项目保持后端中立，不读取文件、不绑定 JSON Schema，也不执行数据库迁移。

## 三、当前已实现能力

Schema 与 FieldSpec 数据模型；Added、Removed、TypeChanged、RequiredChanged 四类差异；backward、forward、full compatibility；带原因的 SchemaChange；RenameHint；migration_steps；JSON 摘要；CLI 与 5,000 字段确定性负载。

## 四、典型应用场景

API 与消息事件版本升级、配置结构演进、数据管道发布检查、数据库迁移前置评审、CI 兼容性门禁。

## 五、与社区项目的差异

Mooncakes 已有 JSON Schema 验证项目。验证器回答数据是否符合单个 Schema；本项目回答两个 Schema 版本改了什么、读写方是否兼容以及应先执行哪些迁移步骤。项目不夸大重命名判断，RenameHint 仅作为候选提示。

## 六、基线与材料说明

申报书只描述公开源码中已实现并有测试覆盖的能力。GitHub 与 GitLink 同步后需核对主分支哈希一致；README、CHANGELOG、RELATED_WORK 与 EVIDENCE 均使用 UTF-8。

## 七、验证与工作量

`moon fmt --check`、`moon check --target all`、Wasm/Wasm-GC 测试、CLI 和 benchmark 均通过。8 项测试覆盖四类变化、两个兼容方向、重命名候选和无变化场景；5,000 字段负载稳定产生 6 项变化。

## 八、后续计划

增加嵌套对象和数组类型、可配置兼容策略、版本链分析、批量迁移规划，以及 Avro/Protobuf/JSON Schema 适配层。
