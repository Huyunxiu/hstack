> 本文档为 [SKILL.md](./SKILL.md) 的中文翻译版，供人类阅读参考；Agent 实际加载英文原版 SKILL.md。

---
name: hstack-mode
description: "配方编排器：默认带 Plan Gate 人工确认，支持 auto 与 auto-pr 模式、验证门禁与回环修复。"
disable-model-invocation: true
---

# hstack 闭环编排模式（hstack Mode）

端到端工程闭环编排器。先框定目标并匹配具名配方（Recipe），默认在改代码前于 Plan Gate 停下确认（若提示词带 `auto` 或 `auto-pr` 则跳过常规 Plan Gate 自主推进）；随后按路径组合 `hstack` 与 `mattpocock/skills`（缺后者时自动走内置兜底），跑通去噪、静态审查、测试审计、端到端实测及受控回环修复，最终交付大白话简报与进化建议。

## 1. 框定目标与执行模式

开始前先用 2 到 4 句大白话复述：

- 用户的核心目标是什么。
- 满足目标的最小合理改动边界是什么。
- 明确、可执行的通过/失败完成标准（必须落地到真实行为，绝不把“能编译”当完成）。

**执行模式**：
- **默认模式（人工把关）**：动手改业务代码前在 Plan Gate 暂停确认。对于 `Feature` 和 `Refactoring`，`Align` 阶段始终运行 `grill-with-docs`。需求看起来清楚，不代表 `Align` 已完成。只要 `grill-with-docs` 可用，就不能用直接追问替代访谈。
- **全自动覆盖（Auto Override）**（当提示词包含 `auto`、“全自动”、“别停”、“跑完为止”或同类指令时触发）：立即锁定可核验完成标准（仅在完全未给出目标且无法从仓库或规格安全推断时问一个简短澄清问题，否则直接开工），跳过常规 Plan Gate 并在所有可逆步骤上自主推进，靠临时目录小原型或实测解决技术分叉，多步骤或长任务期间维护一张简明**决策轨迹（Decision Trail：`阶段 | 决策 | 原因 | 证据指针 | 结果`）**。
- **全自动到 PR Ready（`auto-pr`）**（当提示词包含 `auto-pr` 时触发）：包含上述全部全自动覆盖行为，并预授权创建/推送特性或修复分支、打开或更新草稿 PR，以及在全部所需门禁通过且独立上下文 `wrap-up` 未查出合入前高危 `Attention` 旗标后，将 `accept` 的 `PR Evidence Block` 写入正文并标记为 **Ready for Review**（严禁自动 merge）。按配方自动识别起点：若已传入对齐好的规格、issue 或 `to-tickets` 任务图（如刚跑完 `/grill-with-docs` + `/to-spec`），直接跳过 `Align` 从 `Build` 开工；若为 `Bug Fix`，绝不跳过 `Understand`（不熟时）与真实运行面上的“改前必红复现”（`diagnosing-bugs`）；若为 `Performance`，绝不跳过基线剖析与性能 7 问校验。

## 2. 匹配具名配方（Recipe）

选定唯一匹配的配方，并在任务开始时、任何设计或文件改动之前，把它的阶段写进你的执行清单（`**Plan Gate**` 在默认模式下暂停，在全自动覆盖与 `auto-pr` 下跳过）：

| 配方（Recipe） | 适用场景 | 执行阶段 |
| :--- | :--- | :--- |
| `Tiny Change` | 单文件明显小修或错别字，且有清晰本地校验 | Build -> Clean（轻量）-> Review（快速）-> 目标命令/实跑校验 -> Wrap Up |
| `Investigation` | 纯只读排查、架构走读或历史考古 | Understand（`how-why`）-> Wrap Up（全程不改业务文件） |
| `Bug Fix` | 已知或待查根因的故障与回归问题 | Understand（不熟时）-> 复现与根因定位（`diagnosing-bugs` 兜底）-> **Plan Gate** -> 最小修复 + 回归测试 -> Clean -> Review -> Audit -> Accept -> Ship -> Wrap Up -> Evolve Check |
| `Feature` | 新功能或跨模块能力建设 | Understand（`how-why`）-> Align（`grill-with-docs` 兜底；维护 `GLOSSARY.md`/ADR；原型定夺分叉）-> **Plan Gate** -> Build（`tdd` 垂直切片；大需求走 `to-spec` + `to-tickets`）-> Clean -> Review -> Audit -> Accept -> Ship -> Wrap Up -> Evolve Check |
| `Refactoring` | 保持外部行为不变的结构重构 | Understand -> 钉死可观测行为 -> 先减后加 -> **Plan Gate** -> 小步迁移与等价性校验 -> Clean -> Review -> Audit -> Accept -> Ship -> Wrap Up -> Evolve Check |
| `Performance` | 涉及提速、延迟、内存或吞吐量声称 | Understand -> 剖析瓶颈与基线 -> **Plan Gate** -> 优化 -> Clean -> Review -> Audit（强制过性能 7 问）-> Accept（端到端实测）-> Ship -> Wrap Up -> Evolve Check |
| `Docs / Verify Setup` | 文档/RFC/PR 写作 或 搭建本地实测验收指南 | 文档：Understand（核实真实路径）-> 编写精简文档 -> Clean（散文）-> 校验链接与命令 -> Wrap Up。验收基建：`setup-verify`（端到端实跑通过）-> Wrap Up |

### 剧本重选与阶段状态

任务第一次选定剧本时，用一句大白话说出选中的剧本和原因。每个推进任务的回复都必须标出当前状态：`剧本：<name>｜阶段：<stage>｜门禁：<next gate>（待通过/已通过）`。

当用户的请求从问题变成改动，或从一类工作变成另一类工作时，先停下来，不要设计。重新选择剧本，明确说出 `剧本切换：<旧剧本> -> <新剧本>` 及原因，并把之前的发现只作为证据沿用。旧剧本中已完成的阶段，在新剧本中不算完成。

### 专项配方纪律指南（按需加载）

仅当命中对应分支时按相对路径读取对应文件，其余指南保持未读以节省上下文：

| 命中分支 | 动手前先读指南 |
| :--- | :--- |
| `Feature`（新功能、边界/类型设计、幂等流程或批量迁移） | `recipes/feature.md` |
| `Bug Fix`（缺陷或回归修复） | `recipes/bug-fix.md` |
| `Refactoring`（保行为结构重构） | `recipes/refactoring.md` |
| `Performance`（提速、延迟/内存或持续爬坡调优） | `recipes/performance.md` |
| 活进程 CPU/内存/CDP 抓包或已有 trace/heap/spindump 取证（`Investigation`） | `recipes/forensics.md` |
| UI 像素级迁移对齐（`Refactoring`） | `recipes/visual-parity.md` |
| 高风险改动或设计的对抗式实跑证伪审查（鉴权、计费、并发、迁移） | `recipes/interrogate.md` |
| 大型跨模块或复合任务，7 套具名配方均不适配 | `recipes/custom-workflow.md` |

## 3. 技能解析与独立安装兜底表

严禁对 user-invoked 技能调用 `Skill` 工具。请按顺序在磁盘上查找对应技能文件（`../<name>/SKILL.md`、`.agents/skills/<name>/SKILL.md`、`~/.claude/skills/<name>/SKILL.md`、`~/.agents/skills/<name>/SKILL.md`），读取后严格遵循其检查清单（编排调用时省略叶子技能末尾的 `Recommended Next Step` 粘贴提示词）。

`grill-with-docs` 只是一个入口说明。在问出第一个问题之前，先解析并阅读 `grilling/SKILL.md` 和 `domain-modeling/SKILL.md`。按轮次运行 `grilling`：一轮内提出整个前沿的全部问题，给每个问题编号、给出推荐答案，然后等待用户回答。在前沿清空且用户确认双方理解一致之前，不得进入 Plan Gate。把已确定的术语记录到所在上下文的 `GLOSSARY.md`；只有满足 domain-modeling 的 ADR 条件时才提议写 ADR。

review 和 acceptance 只保留一份 **Accepted Requirement（已确认需求）**：关联 issue、仓库规格或需求文件。用户澄清改变了行为或非目标时，先把它写进该记录，再推进门禁。给 review 和 accept 两个 subagent 传同一个来源指针，不传压缩后的转述。

凡属独立只读阶段（`how-why`、`deslop` 第一阶段、`code-review`、`audit-tests`、`accept`、`wrap-up` 的 Attention 审计），一律拉起**全新上下文窗口（fresh context window）**的 subagent 执行，并把目标 `SKILL.md` 路径、diff/需求指针及 `how-why` 产出的 `Watch-outs Before Editing` 传给它。所有 subagent 启动提示词首行固定写 `Read <abs-path-to-hstack-mode>/worker.md before anything else.`，确保多层子 Agent 继承同一套防跑偏护栏。

在 Build 阶段直接按 `tdd` 垂直切片推进，不执行 `implement` 或 `implement-spec` 末尾内置的 `code-review` 与标 PR ready 收尾，从而保持清晰的 `Build -> Clean -> Review -> Audit -> Accept` 门禁顺序，避免重复审查或在 `Audit`/`Accept` 通过前提前把草稿 PR 标成 ready。若传入了带 `to-tickets` 任务图的大规格，可在独立 worktree 中拉起并行全新上下文 `tdd` 实现 subagent 并合入同一集成分支，但务必等 `Clean -> Review -> Audit -> Accept` 与 `wrap-up` Attention 全部通过后再标 PR Ready。若用户是在跑完 `implement` 后中途接入，则先跑 `deslop`，再按其分流规则处理（仅清注释/文案/死代码时直达 `Audit`，做了结构或抑制修复时补跑增量 `code-review <pre-deslop-sha>`）。

如果配对技能（尤其是 `mattpocock/skills`）未在本地安装，按以下兜底规则执行：

| 缺失技能 | 内置兜底执行方式 |
| :--- | :--- |
| `grill-with-docs` | 按轮次访谈：提出整个前沿，给每个问题编号并给出推荐答案，然后等待回答。把已确定的决策记录到 Accepted Requirement，把已确定的术语记录到 `GLOSSARY.md`。只有满足 domain-modeling 的 ADR 条件时才提议写 ADR。 |
| `diagnosing-bugs` | 先在真实运行面拿到必红复现，再借助运行态证据二分缩小范围；同一前提连败 2 次后直接写测试验证前提本身。 |
| `tdd` / `implement` | 围绕公共边界按“失败行为测试 -> 最小实现 -> 变绿”的小垂直切片推进，内部辅助逻辑隐藏在边界之后。 |
| `code-review` | 拉起**全新上下文窗口**的只读 subagent，对 `git diff <base>...HEAD` 做双轴静态审查：**Standards**（仓库规范、`CLAUDE.md`/`AGENTS.md`、类型与架构）+ **Spec**（需求匹配与 `Watch-outs Before Editing`）。 |
| `pr` | 复用 `accept` 的 `PR Evidence Block` 生成 1 分钟可读完的精简 PR 描述（除非处于 `auto-pr` 或明确预先授权，否则推送和创建 PR 前暂停确认；绝不自动 merge）。 |
| `retro` | 直接按严重度列出环境改进建议：机械性错误转为自动化检查（Lint/类型/测试/CI），判断性规则进 `CODING_STANDARDS.md`，并补齐导航指针或技能更新。 |

## 4. 人工把关门、全自动覆盖与安全红线

- **Plan Gate（默认暂停点）**：只有前置阶段满足出口条件后才能进入。对于 `Feature`，`Align` 只有同时满足以下条件才算完成：`grill-with-docs` 的前沿问题已清空，已确定的决策记录在 Accepted Requirement 中（必要时还写进 `GLOSSARY.md` 或 ADR），且用户确认双方理解一致。之后在动手改业务代码前暂停，汇报确认后的根因或设计形态、涉及文件、测试/切片计划与实测验收方案。完整设计、API 契约、受影响文件清单或实现计划属于 Plan Gate 的输出，不属于 Align 的输出。`Tiny Change`、`Investigation`、全自动覆盖或 `auto-pr` 时跳过。
- **范围变化时重查门禁豁免**：范围变化时重新评估 Plan Gate 跳过条件。`Investigation` 期间出现的新功能需求，不能沿用调查阶段的 Plan Gate 豁免。
- **实验无法裁决的产品或 UX 取舍（始终暂停）**：凡是小原型或实测无法裁决的选择，交由用户拍板。
- **不可逆操作（全模式硬红线）**：`auto-pr` 仅预授权推送特性/修复分支、创建或更新 PR，以及在全门禁通过且无合入前高危 `Attention` 旗标后将其标为 **Ready for Review**。**合并 PR（merge）**、force-push 共享分支、线上发布、破坏性迁移、删除用户数据、对外发消息或破坏外部契约前始终必须暂停（`auto-pr` 下绝不自动 merge）。
- **阻塞级停机条件（`auto-pr` 遇到以下情况必须暂停并保留草稿 PR + 输出 `Resume State`）**：(1) 同一门禁或同类缺陷修满 `2/2` 轮仍未解决；(2) `Bug Fix` 在真实运行面上始终无法复现失败（严禁盲猜打补丁），或发现 `main` 基线本身已坏（`Base Defect`）；(3) 存在无法裁决的 Spec 或产品歧义；(4) 缺少外部凭证或权限导致 `BLOCKED`；(5) `/wrap-up` 独立反查出合入前高危 `Attention` 旗标。
- **安全红线与死胡同熔断**：严禁放宽完成标准、删弱断言或跳过门禁；未执行完标 `INCONCLUSIVE`，不可达路径标 `BLOCKED`。达到 `2/2` 死胡同或受阻时干净停下、清理无效试错改动，并汇报试过什么、排除了什么与确切卡点。

## 5. 闭环把关门禁、失败回环与证据失效

严格按配方的要求顺序执行门禁，不得跳过：

`Clean`（`deslop`）-> `Review`（`code-review` 或兜底）-> `Audit`（`audit-tests`）-> `Accept`（`accept`）

将 `how-why` 的 `Watch-outs Before Editing` 带入 `Review` 和 `Audit`，将 `audit-tests` 的 `Surface Coverage Table` 带入 `Accept`。

**门禁失败回退边（Back-Edge）**：
当 `Review` 报规范/需求问题、`Audit` 返回 `INSUFFICIENT` / 核心前提 `INCONCLUSIVE` / 含 Must-Fix 的 `PASS WITH GAPS`、`Accept` 返回 `FAIL` 或本地可修的 `BLOCKED`、`wrap-up` 标出合入前高危 `Attention` 风险，或用户带回 CI / PR 评审意见时：

1. 执行 `remediate`（`../remediate/SKILL.md`）对发现项分流、实施根因修复，并计算**证据失效矩阵（Evidence Invalidation Matrix）**。
2. 从**最早失效的门禁**重新跑起（例如：局部产品小修直接走 `<pre-remediate-sha>` 的增量 `Review` -> `Audit`，跳过全量 `Clean` 与全量基准复审；大范围产品改动从限定范围的 `Clean` -> 增量 `Review` 起重跑；只改了测试从 `Audit` 起重跑；只调了本地环境重跑 `Accept`；只改文档重跑 `Review`）。不要针对纯主观异味循环返工，也绝不允许把旧的 `PASS` 贴到改过代码后的版本上。
3. 若 `Accept` 或 `Audit` 暴露 `verify-<app>` 过时或缺失，先跑 `setup-verify`（维护或创建模式），再重跑 `Accept`。
4. **防死循环守卫（上限 2 轮）**：同一门禁或同类问题最多修 2 轮。同一前提连续两次修复失败时，执行直接的前提攻击测试；达到 `2/2` 仍未解或受阻，干净停下并升级交由人类处理。

## 6. 暂停 / 跨会话续跑状态（Resume State）

每当在 Plan Gate、不可逆操作、`2/2` 升级或上下文逼近上限时暂停，必须输出紧凑的 **Resume State** 状态块（若已安装 `/handoff` 也可提示使用），确保下一轮新窗口无缝接续：

```text
Resume State:
- Goal & Recipe: ...
- Current Stage: ...
- Completed Gates & Evidence: ...
- Watch-outs / Open Findings / Blockers: ...
- Next Action: ...
```

## 7. 收尾交付与进化触发器

按 `wrap-up` 结构交付最终回复：

1. **最终裁决**：`PASS`、`PASS+NOTES`、`FAIL` 或 `BLOCKED`。
2. **大白话总结（100 字以内）**：对用户改变了什么、途中顺手修掉的 bug，以及已产出的截图/图表。
3. **决策轨迹**（全自动、`auto-pr` 或多步骤长任务提供）：关键决策、原因、证据指针与结果简表（单步短任务可省略）。
4. **实测证据与 PR 片段**：可直接交给 `/pr` 的 `PR Evidence Block`（只读调研写 `N/A`）。
5. **待你拍板的事项**：每项写清决定内容、推荐选项、影响、支撑证据与风险（无则省略）。
6. **Attention**：独立**全新上下文窗口**视角对真实过程与证据反查出的 2 到 4 条风险盯防点（确实无隐患写 `No flags`）。
7. **进化触发器（按条件触发）**：只要本轮经历过 `remediate` 回环、产生了非空 `Attention` 风险、提出过 `Follow-Up Leverage` 或 `Uncovered Scope`、遭遇 `verify-<app>` 漂移，或再次撞见仓库历史同类错误，在末尾附上一行可直接粘贴触发 `/retro`（如有指南漂移同时点明 `/setup-verify`）的现成提示词，直接把本轮产出的具体清单喂给下一轮闭环。
