> 本文档为 [SKILL.md](./SKILL.md) 的中文翻译版，供人类阅读参考；Agent 实际加载英文原版 SKILL.md。

---
name: hstack-help
description: "闭环总控路由：映射 mattpocock/skills 与 hstack 的全阶段、失败回环与任务配方。"
disable-model-invocation: true
---

# hstack 闭环导航与帮助（hstack Help）

把任意工程处境精确路由到 `mattpocock/skills` 与 `hstack` 组成的下一跳动作或回环修复边。

这是一个**路由器**：先判断用户当前所处阶段与配方，推荐之前先阅读目标技能的 `SKILL.md`，最后给出精确的下一步 slash command 以及可直接复制发送的一行提示词。严禁代替人类调用 user-invoked 技能的 `Skill` 工具。

## 两种总入口模式

- **`/hstack-help`**：手动分步路由器（只指明下一跳命令或回环边，由你手动触发）。
- **`/hstack-mode`**：配方编排器（框定目标、匹配配方，默认在 Plan Gate 等你确认；加 `auto` 或“全自动”自主跑完可逆闭环；加 `auto-pr` 则按配方自动跑到门禁全绿并标 PR Ready，仅在阻塞级问题停下且绝不自动 merge）。

## 完整闭环地图（`mattpocock/skills` + `hstack`）

### 正向主链（1 到 9）
1. **理解现状** -> `/how-why`（`hstack`）：只读梳理运行机制与 Git/PR 历史动机，产出 `Watch-outs Before Editing`。
2. **需求对齐** -> `/grill-with-docs`（`matt`），按需配合 `/wayfinder`、`/prototype`、`/research`（`matt`）：沉淀为 `GLOSSARY.md` 与 ADR。只保留一份 **Accepted Requirement（已确认需求）**：用户澄清改变了行为或非目标时，写进关联 issue 或仓库规格；`/code-review` 和 `/accept` 使用该记录，不用聊天摘要。
3. **实现与初审** -> `/to-spec` -> `/to-tickets` -> `/implement` 或 `/implement-spec`（`matt`），内部已包含 `/tdd` 与初次 `/code-review`（若建了草稿 PR，务必等 `/audit-tests` 与 `/accept` 通过后再标 ready）。疑难缺陷或未走内置审查的手动切片走 `/diagnosing-bugs` 或 `/tdd`（`matt`）。若初次 CR 报出 Spec 或硬规范缺陷，先通过 `/remediate` -> 增量 `/code-review <pre-remediate-sha>` 收敛后再往下走。
4. **去噪清理** -> `/deslop`（`hstack`）：在 CR 收敛之后、`/audit-tests` 之前集中跑一次（绝不夹在每一轮 `cr <-> remediate` 中间），清理 AI 冗余代码、叙事废话注释、危险抑制与 AI 腔文案。下一步：若阶段 3 走过 `/implement` 或 `/implement-spec` 且仅清理注释、文案或死代码，直达 `5. Audit`（仅当做了结构重构或抑制根因修复时补跑一次增量 `/code-review <pre-deslop-sha>`）；若阶段 3 未跑过 `/code-review`，则接 `/code-review <base>` -> `5. Audit`。
5. **测试完备性审计** -> `/audit-tests`（`hstack`）：审计运行面匹配、测试反事实有效性、爆炸半径证据阶梯与性能 7 问。
6. **端到端实测验收** -> `/accept`（`hstack`），配合 `/setup-verify`（`hstack`）：产出裁决与 `PR Evidence Block`。
7. **PR 交付** -> `/pr`（`matt`）：直接复用 `/accept` 的 `PR Evidence Block` 开 PR。
8. **人类同步简报** -> `/wrap-up`（`hstack`）：100 字以内大白话总结、待拍板清单与独立视角的 `Attention` 风险审计。
9. **复盘与进化** -> `/retro`（`matt`），定期配合 `/improve-codebase-architecture`（`matt`）。

### 三条关键回环与反哺边
- **门禁 / CI / 风险回环边**：只要 `/code-review`、`/audit-tests`（`Must Fix` / `INSUFFICIENT` / `UNPROVEN`）、`/accept`（`FAIL` / 本地 `BLOCKED`）、`/wrap-up` 高危 `Attention` 旗标或 CI / PR 评审发现问题 -> 执行 **`/remediate`**（`hstack`）-> 按**证据失效矩阵**计算需要重跑的门禁 -> 从最早失效的那一关恢复。四条 CR 防死循环守卫：(1) 局部产品修复只跑增量 `/code-review <pre-remediate-sha>`，绝不重跑全量 `/code-review <base>`；(2) Spec 缺陷与硬规范违例清零后，纯主观 Fowler 异味直接拒绝并推进 `/audit-tests`；(3) 绝不把 `/deslop` 夹进每轮 `cr <-> remediate` 中间（仅大范围跨文件重写时对修复 diff 做限定范围去噪）；(4) 同类问题硬上限 2 轮（满 2 轮即停手核对 `Accepted Requirement` 或做前提攻击测试，绝不开第 3 轮），且 `/audit-tests` 后仅改测试时只重跑 `/audit-tests`，不回头重跑 `/code-review`。
- **验证基建漂移环**：`/accept` 或 `/audit-tests` 发现本地验收指南过时或缺失 -> 执行 **`/setup-verify`**（`hstack` 维护或创建模式；维护时收窄到受影响特性）-> 重跑 `/accept`。
- **长期进化反哺环**：把 `/wrap-up` 的 `Attention` 旗标、`/audit-tests` 的 `Follow-Up Leverage`、`/accept` 的 `Uncovered Scope` 与 `/deslop` 暂缓的约束固化建议 -> 喂给 **`/retro`**（`matt`），直接升级自动化检查、编码规范、导航指针、技能与 `verify-<app>`，加固下一次开发循环。

## 全场景速查路由表（覆盖 `hstack` 全部 9 个技能 + `matt`）

| 当前处境 | 推荐下一步命令 | 来源 |
| :--- | :--- | :--- |
| 准备改不太熟悉的老模块或存量代码 | `/how-why <目标>` | `hstack` |
| 准备把需求边界、术语表和 ADR 聊透对齐 | `/grill-with-docs` | `matt` |
| 遇到顽固或间歇性复现的疑难 Bug | `/diagnosing-bugs` | `matt` |
| 刚跑完 `/implement(-spec)` 与 CR 收敛，或手改完代码，需要清废话注释、危险抑制、冗余与 AI 腔 | `/deslop` | `hstack` |
| 未初审 diff 需要全量双轴审查（`<基准>`），或 `/remediate` / 结构性 `/deslop` 修复后需要增量复审（`<pre-*-sha>`） | `/code-review <基准或SHA>` | `matt` |
| 单测已绿，但担心虚绿、过度 mock、漏爆炸半径或性能测假了 | `/audit-tests` | `hstack` |
| 合并或发 PR 前需要真实运行态端到端验收证据 | `/accept` | `hstack` |
| 门禁不通过、CI 挂了、PR 被提评审意见或 `Attention` 标出高危风险 | `/remediate` | `hstack` |
| 每次验收都要反复教启动/驱动方式，或 `verify-*` 已过时 | `/setup-verify` | `hstack` |
| 准备写 PR 描述并贴入 `/accept` 产出的实测证据 | `/pr` | `matt` |
| 阶段收尾或交接，需要大白话简报、待拍板清单与风险盯防 | `/wrap-up` | `hstack` |
| 本轮踩过坑、经历返工、留有 `Attention` 风险或仓库重复犯错 | `/retro` | `matt` |
| 想用一条总命令按配方跑完半自动、全自动或直达 PR Ready 的闭环 | `/hstack-mode`（`auto` 或 `auto-pr`） | `hstack` |

## 按任务选择 7 套具名配方（不搞教条仪式）

| 配方（Recipe） | 推荐执行路径 |
| :--- | :--- |
| `Tiny Change` | `/implement`（已含初审）或直接最小改动 -> 轻量 `/deslop`（按需）->（直接改动时补 `/code-review`）-> 目标命令/实跑校验 -> `/pr` / `/wrap-up` |
| `Investigation` | `/how-why` -> `/wrap-up`（全程只读，不改产品代码） |
| `Bug Fix` | `/how-why`（不熟时）-> `/diagnosing-bugs` -> 修复 + 回归测试 -> `/deslop` -> `/code-review` -> `/audit-tests` -> `/accept` -> `/pr` -> `/wrap-up` -> `/retro`（若值得沉淀） |
| `Feature` | `/how-why`（不熟时）-> `/grill-with-docs` -> `/to-spec` + `/to-tickets`（大需求）-> `/implement` 或 `/implement-spec`（保持 draft PR；先收敛硬 CR 缺陷）-> `/deslop`（仅结构/抑制修复时补增量 `/code-review`）-> `/audit-tests` -> `/accept` -> `/pr` -> `/wrap-up` -> `/retro` |
| `Refactoring` | `/how-why` -> 钉死当前行为 -> 先减后加 -> 分步迁移 -> `/deslop` -> `/code-review` -> `/audit-tests` -> `/accept` -> `/pr` -> `/wrap-up` |
| `Performance` | `/how-why` -> 剖析瓶颈与基线 -> 优化 -> `/deslop` -> `/code-review` -> `/audit-tests`（强制过性能 7 问）-> `/accept` -> `/pr` -> `/wrap-up` |
| `Docs / Verify Setup` | 文档：核实仓库真实路径 -> 编写精简文档 -> `/deslop`（散文）-> `/wrap-up`。验收基建：`/setup-verify` -> `/accept` |

`/deslop` 的摆放位置：走 `/implement` 或 `/implement-spec` 时，先把硬 CR 缺陷收敛完（通过 `/remediate` + 增量 `/code-review <pre-remediate-sha>`），再在 `/audit-tests` 前集中跑一次 `/deslop`（仅清注释/文案/死代码时直达 `/audit-tests`）。走未内置审查的路径（`/tdd`、`/diagnosing-bugs`、`/hstack-mode`）时，保持 `/deslop` -> `/code-review <base>` -> `/audit-tests`。针对专项分支（`feature`、`bug-fix`、`refactoring`、`performance`、`forensics`、`visual-parity`、`interrogate`、`custom-workflow`），`/hstack-mode` 会从 `skills/hstack-mode/recipes/` 按需加载对应纪律指南。

## 未安装 `mattpocock/skills` 时的独立兜底

即使用户只装了 `hstack`，闭环也不会断链：
- 缺 `/grill-with-docs`：按轮次访谈。提出整个前沿，给每个问题编号并给出推荐答案，然后等待回答。把已确定的决策记录到 Accepted Requirement，把已确定的术语记录到 `GLOSSARY.md`。
- 缺 `/diagnosing-bugs`：先在真实运行面拿到必红复现，用运行态证据二分查根因，连败两次直接测共享前提。
- 缺 `/tdd` 或 `/implement`：围绕公共边界按“失败行为测试 -> 最小实现 -> 变绿”的小垂直切片开发。
- 缺 `/code-review`：拉起**全新上下文窗口**的只读 subagent，对 `git diff <base>...HEAD` 做 Standards + Spec 双轴审查。
- 缺 `/pr` 或 `/retro`：复用 `/accept` 的 `PR Evidence Block` 写 1 分钟可读完的精简 PR 描述；缺 `/retro` 时直接按优先级列出最该补齐的自动化检查（Lint/类型/测试/CI）、编码规范或导航指针改进建议。

## 阶段边界与中途续跑

当上下文接近有效区间上限或任务跨会话推进时，在阶段边界明确做出切换选择（`Continue`、`/clear`、`/compact`、`/handoff` 或将重度读取/审查丢给 `Subagent`），并在暂停前留下紧凑的 **Resume State**（目标与配方 | 当前阶段 | 已过门禁与证据 | 未决问题或阻塞 | 下一步动作）。

## 输出格式

指出用户当前所处的配方与闭环阶段，给出最推荐的下一条 slash command（包括必要时应触发的 `/remediate` 或 `/setup-verify` 回环），并附上一行可直接粘贴触发的简短提示词。
