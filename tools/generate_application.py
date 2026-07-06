from pathlib import Path
from reportlab.lib import colors
from reportlab.lib.enums import TA_CENTER
from reportlab.lib.pagesizes import A4
from reportlab.lib.styles import ParagraphStyle
from reportlab.lib.units import mm
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.platypus import SimpleDocTemplate, Paragraph, Spacer, Table, TableStyle, PageBreak

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "output" / "pdf" / "MoonSchemaDiffKit_项目申报书_提交版.pdf"
pdfmetrics.registerFont(TTFont("CN", r"C:\Windows\Fonts\msyh.ttc", subfontIndex=0))
pdfmetrics.registerFont(TTFont("CNB", r"C:\Windows\Fonts\msyhbd.ttc", subfontIndex=0))

body = ParagraphStyle("body", fontName="CN", fontSize=9.3, leading=16, textColor=colors.HexColor("#202A30"))
heading = ParagraphStyle("heading", fontName="CNB", fontSize=13, leading=18, textColor=colors.HexColor("#18546E"), spaceBefore=8, spaceAfter=5)
title = ParagraphStyle("title", fontName="CNB", fontSize=17, leading=25, alignment=TA_CENTER, textColor=colors.HexColor("#173E52"), spaceAfter=18)

def p(text, style=body):
    return Paragraph(text, style)

OUT.parent.mkdir(parents=True, exist_ok=True)
doc = SimpleDocTemplate(str(OUT), pagesize=A4, leftMargin=18*mm, rightMargin=18*mm, topMargin=16*mm, bottomMargin=15*mm)
story = [p("MoonSchemaDiffKit：面向 MoonBit 的结构化 Schema 演进分析与<br/>兼容性解释基础库", title), p("一、基本信息", heading)]
rows = [
    ["项目名称", "MoonSchemaDiffKit：面向 MoonBit 的结构化 Schema 演进分析与兼容性解释基础库"],
    ["参赛者", "范梓筠"], ["联系方式", "13538925254"],
    ["GitHub 仓库", "https://github.com/Fzj8657/MoonSchemaDiffKit"],
    ["GitLink 仓库", "https://www.gitlink.org.cn/fzj789/MoonSchemaDiffKit"],
    ["项目方向", "MoonBit 基础生态库 / Schema 演进 / 兼容性分析"], ["是否为移植项目", "否"],
]
table = Table([[p(a), p(b)] for a,b in rows], colWidths=[88*mm, 88*mm])
table.setStyle(TableStyle([("GRID",(0,0),(-1,-1),0.6,colors.HexColor("#333333")),("VALIGN",(0,0),(-1,-1),"MIDDLE"),("LEFTPADDING",(0,0),(-1,-1),6),("RIGHTPADDING",(0,0),(-1,-1),6),("TOPPADDING",(0,0),(-1,-1),4),("BOTTOMPADDING",(0,0),(-1,-1),4)]))
story += [table, Spacer(1,7)]
sections1 = [
("二、项目简介","MoonSchemaDiffKit 比较两个结构化 Schema 版本，识别字段新增、删除、类型变化和必填性变化，分别判断向后与向前兼容性，并输出原因、重命名候选和迁移步骤。项目保持后端中立，不读取文件、不绑定 JSON Schema，也不执行数据库迁移。"),
("三、当前已实现能力","Schema 与 FieldSpec 数据模型；Added、Removed、TypeChanged、RequiredChanged 四类差异；backward、forward、full compatibility；带原因的 SchemaChange；RenameHint；migration_steps；JSON 摘要；CLI 与 5,000 字段确定性负载。"),
("四、典型应用场景","API 与消息事件版本升级；配置结构演进；数据管道发布检查；数据库迁移前置评审；CI 兼容性门禁。")]
for h,t in sections1: story += [p(h,heading),p(t)]
story += [PageBreak()]
sections2 = [
("五、与社区项目的差异","Mooncakes 已有 YumeCross/schema 与 mizchi/jsonschema 等 JSON Schema 验证项目。验证器回答“数据是否符合单个 Schema”；本项目回答“两个 Schema 版本改了什么、读写方是否兼容、应先执行哪些迁移步骤”。项目不夸大重命名判断，RenameHint 仅作为候选提示。"),
("六、基线与材料说明","申报书只描述公开源码中已实现并有测试覆盖的能力。GitHub 与 GitLink 同步后需核对主分支哈希一致；README、CHANGELOG、RELATED_WORK 与 EVIDENCE 均使用 UTF-8。"),
("七、验证与工作量","moon fmt --check、moon check --target all、Wasm/Wasm-GC 测试、CLI 和 benchmark 均通过。8 项测试覆盖四类变化、两个兼容方向、重命名候选和无变化场景；5,000 字段负载稳定产生 6 项变化。仓库包含四后端 CI、协作模板、更新日志、社区差异与功能证据。"),
("八、后续计划","增加嵌套对象和数组类型、可配置兼容策略、版本链分析、批量迁移规划，以及 Avro、Protobuf、JSON Schema 适配层。")]
for h,t in sections2: story += [p(h,heading),p(t)]
doc.build(story)
