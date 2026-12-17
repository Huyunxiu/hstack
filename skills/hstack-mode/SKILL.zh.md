> 本文档为 [SKILL.md](./SKILL.md) 的中文翻译版，供人类阅读参考；Agent 实际加载英文原版 SKILL.md。

---
name: hstack-mode
description: "人工把关配方编排器：框定目标、Plan Gate 确认、配方执行、失败回环修复并收尾。"
disable-model-invocation: true
---

# hstack 人工把关编排模式（hstack Mode）

带人工把关门的端到端工程闭环编排器。先框定目标并匹配具名配方（Recipe），在改代码前于 Plan Gate 停下确认；确认后按路径组合 `hstack` 与 `mattpocock/skills`（缺后者时自动走内置兜底），跑通去噪、静态审查、测试审计、端到端实测及失败回环修复，最终交付大白话简报与进化建议。

## 1. 框定目标与可选破局打磨

开始前先用 2 到 4 句大白话复述：

- 用户的核心目标是什么。
- 满足目标的最小合理改动边界是什么。
- 明确、可执行的通过/失败完成标准（必须落地到真实行为，绝不把“能编译”当完成）。

若需求偏浅或领域术语模糊，动手前先按 `sharpen`（`../sharpen/SKILL.md`）或 `reframe`（`../reframe/SKILL.md`）重写提示词，并和用户确认后再进入流程。

## 2. 匹配具名配方（Recipe）

选定唯一匹配的配方，在改任何文件前把它的阶段写进你的执行清单：

| 配方（Recipe） | 适用场景 | 执行阶段 |
| :--- | :--- | :--- |
| `Tiny Change` | 单文件明显小修或错别字，且有清晰本地校验 | Build -> Clean（轻量）-> Review（快速）-> 目标命令/实跑校验 -> Wrap Up |
| `Investigation` | 纯只读排查、架构走读或历史考古 | Understand（`how-why`）-> Wrap Up（全程不改业务文件） |
| `Bug Fix` | 已知或待查根因的故障与回归问题 | Understand（不熟时）-> 复现与根因定位（`diagnosing-bugs` 兜底）-> **Plan Gate** -> 最小修复 + 回归测试 -> Clean -> Review -> Audit -> Accept -> Ship -> Wrap Up -> Evolve Check |
| `Feature` | 新功能或跨模块能力建设 | Understand（`how-why`）-> Align（`grill-with-docs` 兜底；维护 `GLOSSARY.md`/ADR；原型定夺分叉）-> **Plan Gate** -> Build（`tdd` 垂直切片；大需求走 `to-spec` + `to-tickets`）-> Clean -> Review -> Audit -> Accept -> Ship -> Wrap Up -> Evolve Check |
| `Refactoring` | 保持外部行为不变的结构重构 | Understand -> 钉死可观测行为 -> 先减后加 -> **Plan Gate** -> 小步迁移与等价性校验 -> Clean -> Review -> Audit -> Accept -> Ship -> Wrap Up -> Evolve Check |
| `Performance` | 涉及提速、延迟、内存或吞吐量声称 | Understand -> 剖析瓶颈与基线 -> **Plan Gate** -> 优化 -> Clean -> Review -> Audit（强制过性能 7 问）-> Accept（端到端实测）-> Ship -> Wrap Up -> Evolve Check |
| `Docs / Verify Setup` | 文档/RFC/PR 写作 或 搭建本地实测验收指南 | 文档：Understand（核实真实路径）-> `technical-writing` -> Clean（散文）-> 校验链接与命令 -> Wrap Up。验收基建：`setup-verify`（端到端实跑通过）-> Wrap Up |

## 3. 技能解析与独立安装兜底表

严禁对 user-invoked 技能调用 `Skill` 工具。请按顺序在磁盘上查找对应技能文件（`../<name>/SKILL.md`、`.agents/skills/<name>/SKILL.md`、`~/.claude/skills/<name>/SKILL.md`、`~/.agents/skills/<name>/SKILL.md`），读取后严格遵循其检查清单与交接契约。

review 和 acceptance 只保留一份 **Accepted Requirement（已确认需求）**：关联 issue、仓库规格或需求文件。用户澄清改变了行为或非目标时，先把它写进该记录，再推进门禁。给 review 和 accept 两个 subagent 传同一个来源指针，不传压缩后的转述。

凡属独立只读阶段（`how-why`、`deslop` 第一阶段、`code-review`、`audit-tests`、`accept`、`wrap-up` 的 Attention 审计），一律拉起**全新上下文窗口（fresh context window）**的 subagent 执行，并把目标 `SKILL.md` 路径、diff/需求指针及 `how-why` 产出的 `Watch-outs Before Editing` 传给它。

在 Build 阶段直接按 `tdd` 垂直切片推进，不执行 `implement` 或 `implement-spec` 末尾内置的 `code-review` 与标 PR ready 收尾，从而保持清晰的 `Build -> Clean -> Review -> Audit -> Accept` 门禁顺序，避免重复审查或在 `Audit`/`Accept` 通过前提前把草稿 PR 标成 ready。若用户是在跑完 `implement` 后中途接入，则先跑 `deslop`，再按其分流规则处理（仅清注释/文案/死代码时直达 `Audit`，做了结构或抑制修复时补跑增量 `code-review <pre-deslop-sha>`）。

如果配对技能（尤其是 `mattpocock/skills`）未在本地安装，按以下兜底规则执行：

| 缺失技能 | 内置兜底执行方式 |
| :--- | :--- |
| `grill-with-docs` | 当面梳理并对齐目标、边界、数据结构与边缘态；若仓库维护了 `GLOSSARY.md` 或 ADR 则同步更新。 |
| `diagnosing-bugs` | 先在真实运行面拿到必红复现，再借助运行态证据二分缩小范围；同一前提连败 2 次后直接写测试验证前提本身。 |
| `tdd` / `implement` | 围绕公共边界按“失败行为测试 -> 最小实现 -> 变绿”的小垂直切片推进，内部辅助逻辑隐藏在边界之后。 |
| `code-review` | 拉起**全新上下文窗口**的只读 subagent，对 `git diff <base>...HEAD` 做双轴静态审查：**Standards**（仓库规范、`CLAUDE.md`/`AGENTS.md`、类型与架构）+ **Spec**（需求匹配与 `Watch-outs Before Editing`）。 |
| `pr` | 用 `technical-writing` 清晰度标准 + `accept` 的 `PR Evidence Block` 生成 1 分钟可读完的 PR 描述（推送和创建 PR 前暂停确认）。 |
| `retro` | 直接运行 `reflect` 的轨道一与轨道二。 |

## 4. 人工把关门（何时必须暂停）

- **Plan Gate（默认暂停点）**：在 Understand/Align 之后、动手改业务代码之前暂停，汇报确认后的根因或设计形态、涉及文件、测试/切片计划与实测验收方案，等用户拍板。（仅 `Tiny Change`、`Investigation` 或用户明确跳过时例外。）
- **实验无法裁决的产品或 UX 取舍**：交由用户选择。
- **不可逆操作**：推送共享分支、force-push、未经要求直接开/合 PR、线上发布、破坏性迁移、删除用户数据或破坏外部契约前必须暂停。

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
3. **实测证据与 PR 片段**：可直接交给 `/pr` 的 `PR Evidence Block`（只读调研写 `N/A`）。
4. **待你拍板的事项**：每项写清决定内容、推荐选项、影响、支撑证据与风险（无则省略）。
5. **Attention**：独立**全新上下文窗口**视角对真实过程与证据反查出的 2 到 4 条风险盯防点（确实无隐患写 `No flags`）。
6. **进化触发器（按条件触发）**：只要本轮经历过 `remediate` 回环、产生了非空 `Attention` 风险、提出过 `Follow-Up Leverage` 或 `Uncovered Scope`、遭遇 `verify-<app>` 漂移，或再次撞见仓库历史同类错误，在末尾附上一行可直接粘贴触发 `/reflect`（如有指南漂移同时点明 `/setup-verify`）的现成提示词，直接把本轮产出的具体清单喂给下一轮闭环。
