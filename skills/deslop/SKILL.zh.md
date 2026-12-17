> 本文档为 [SKILL.md](./SKILL.md) 的中文翻译版，供人类阅读参考；Agent 实际加载英文原版 SKILL.md。

---
name: deslop
description: "清理 diff 中的 AI 冗余代码、叙事废话注释、危险类型抑制与 AI 腔文档。"
disable-model-invocation: true
---

# 提交前去噪与清注释（Deslop）

在实现完成之后、进入审查或测试审计之前，清理 diff 中的 AI 冗余代码、废话注释、掩盖问题的类型/Lint 抑制以及浮夸的 AI 腔文案。

## 审查范围

如果调用方指定了具体文件或提交范围，就按指定范围处理；否则默认检查当前分支相对基准分支的 diff（默认 `main`，即 `git diff main...HEAD`）以及工作区未提交的改动。

## 第一阶段：独立审计

拉起一个**全新上下文窗口（fresh context window）**的只读 subagent 来审查作用域内的 diff（写代码的人往往会替自己的注释和兜底辩护，换一双新眼睛才能审干净），按三类排查并汇报：

1. **代码冗余（Code Slop）**
   - 针对不可能发生的状态或已在上游校验过的输入写的重复防御分支。
   - 无人使用的兼容兜底代码、未使用的参数，以及当前需求根本用不到的推测性抽象。
   - 只做单纯透传、没有信息增量的薄包装函数。
   - 顺手改到、但与本次任务无关的夹带修改。

2. **注释与规则抑制**
   执行严格的保留白名单，只有以下几类注释允许留下：
   - 法律声明或 License 文件头。
   - 定义公开 API 契约的文档注释。
   - 受限于我们无法改变的外部依赖、平台、厂商或协议的非显而易见行为说明。
   - 解释代码无法直接表达约束的 Issue 或 RFC 链接。
   - 纯格式化工具忽略注释（如 `prettier-ignore`）。

   其余一律标记删除：复述代码的叙事注释（如“递增计数器”）、分隔横幅、注释掉的死代码、妥协借口以及长篇自证清白的解释。
   - 如果某条注释是在解释**我们自己代码**里的反直觉写法，标记删除该注释，并指出具体符号，通过重命名、抽函数或加类型让代码自明。
   - 审计 `@ts-ignore`、`@ts-expect-error`、`eslint-disable` 等抑制注释。如果被屏蔽的规则本身是在保护正确性或类型安全，标记删掉抑制注释并修复底层根因。
   - 遇到“请勿删除”“必须保持顺序”之类约束注释时，先追查该符号和 Git 历史。

3. **文档 AI 腔（Prose Slop）**（diff 中的文档、README、报错或说明文本）
   排查常见 AI 写作套路：
   - 浮夸高频词（如 `delve`、`crucial`、`leverage`、`underscore`、`landscape`、`foster`、`enhance`、`paradigm`、`vibrant`、`testament` 等及其对应中文空话“赋能”“抓手”“深耕”“生态位”“至关重要”）。
   - 凑字数连接词（如 `in order to`、`it is important to note that`、没有实质信息的末尾 `-ing` 分词从句）。
   - 模板化句式（如“不仅……而且……”、强行凑三点排比、加粗小标题后把本句复述一遍、空洞的总结收尾）。
   - 装饰性 emoji、过度加粗，以及滥用破折号替代句号或逗号。

## 第二阶段：清理与最小修复

1. 删除确认的代码冗余、白名单之外的注释与文案 AI 腔。严禁修改作用域之外的文件或行为。
2. 对第一阶段标出的自写代码怪异处与危险抑制，在作用域内实施最小根因修复，禁止再套一层症状兜底。
3. 对真实存在的约束注释（如“请勿删除”），向用户提出成本最低的结构化固化方案（类型约束、行为测试或 lint 规则）。等待用户确认后再新增护栏；确认后先落地硬检查，再删注释。
4. 用具体动词、机制和数字重写被标出的 AI 腔文案。

## 第三阶段：验证

清理完成后重新运行项目的类型检查、linter 与受影响的测试，证明没有任何行为退化。

## 输出报告

按以下条目汇报：删除的代码冗余、按文件统计的注释删除数量、保留的注释及命中的白名单条款、已实施的最小重构与抑制修复、约束固化建议，以及验证命令的原始通过输出。最后附一段 **下一步建议（Recommended Next Step）**：
- 若此前已走 `/implement` 或 `/implement-spec`（末尾已含 `code-review` 且初审硬缺陷已收敛）：当本次清理仅删除注释、AI 腔文案或无用死代码（未做行为或结构改动）时，跳过重复审查直达 `/audit-tests`；若第二阶段实施了结构重构或抑制根因修复，则点明针对清理提交的增量 `/code-review <pre-deslop-sha>`，随后再进 `/audit-tests`。
- 若 diff 尚未经过任何审查（例如来自手动 `/tdd`、`/diagnosing-bugs`、`/hstack-mode` 或手动修改）：点明 `/code-review <base>`。
- 若本次是在 `/remediate` 大范围重写之后做的局部去噪（且此前已跑过 `/code-review <base>`）：点明增量 `/code-review <pre-remediate-sha>`（不要重跑全量 `/code-review <base>`），随后推进到 `/audit-tests`。
- 无论哪种情况，若仍有暂缓固化的约束建议则一并提示 `/retro`（`matt`），并提供一行粘贴即用提示词。

## 交接契约

- **消费输入（Consumes）**：作用域内的 diff（`git diff <base>...HEAD` + 工作区改动）以及 `/how-why` 的 `Watch-outs Before Editing`（若有）。
- **产出结果（Produces）**：去噪后的 diff 与 `Cleanup Report`（删除清单、抑制修复、约束固化建议与验证原始输出）。
- **下一步（Next）**：`/implement(-spec)` 且 CR 收敛之后 -> 仅清注释/文案/死代码时直达 `/audit-tests`，若第二阶段动了结构重构或抑制修复则跑增量 `/code-review <pre-deslop-sha>` -> `/audit-tests`；未审查过的 diff -> `/code-review <base>`；`/remediate` 大范围重写后的局部去噪 -> 增量 `/code-review <pre-remediate-sha>` -> `/audit-tests`；将尚未固化的约束建议带入 `/retro`（`matt`）。
