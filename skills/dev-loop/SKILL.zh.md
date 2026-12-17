> 本文档为 [SKILL.md](./SKILL.md) 的中文翻译版，供人类阅读参考；Agent 实际加载英文原版 SKILL.md。

---
name: dev-loop
description: "闭环总控路由：映射 mattpocock/skills 与 hstack 的全阶段、失败回环与任务配方。"
disable-model-invocation: true
---

# 工程闭环总控路由（Dev Loop）

把任意工程处境精确路由到 `mattpocock/skills` 与 `hstack` 组成的下一跳动作或回环修复边。

这是一个**路由器**：先判断用户当前所处阶段与配方，推荐之前先阅读目标技能的 `SKILL.md`，最后给出精确的下一步 slash command 以及可直接复制发送的一行提示词。严禁代替人类调用 user-invoked 技能的 `Skill` 工具。

## 三种总入口模式

- **`/dev-loop`**：手动分步路由器（只指明下一跳命令或回环边，由你手动触发）。
- **`/hstack-mode`**：人工把关配方编排器（框定目标、匹配配方、Plan Gate 等你确认、强制跑完门禁与回环修复并收尾）。
- **`/hstack-auto-mode`**：全自动配方编排器（锁定可检查完成标准后自主跑完全流程，自动走受控回环，只在硬红线前停下）。

## 完整闭环地图（`mattpocock/skills` + `hstack`）

### 正向主链（0 到 10）
0. **破局思考（可选）** -> `/sharpen` 或 `/reframe`（`hstack`）：先把浅需求打深，或提炼专家领域术语再开工。
1. **理解现状** -> `/how-why`（`hstack`）：只读梳理运行机制与 Git/PR 历史动机，产出 `Watch-outs Before Editing`。
2. **需求对齐** -> `/grill-with-docs`（`matt`），按需配合 `/wayfinder`、`/prototype`、`/research`（`matt`）：沉淀为 `GLOSSARY.md` 与 ADR。只保留一份 **Accepted Requirement（已确认需求）**：用户澄清改变了行为或非目标时，写进关联 issue 或仓库规格；`/code-review` 和 `/accept` 使用该记录，不用聊天摘要。
3. **拆解实现** -> `/to-spec` -> `/to-tickets` -> `/implement` 或 `/implement-spec` + `/tdd`（`matt`）；顽固缺陷走 `/diagnosing-bugs`（`matt`）。注意：`/implement` 与 `/implement-spec` 末尾已内置一次 `/code-review`（且 `/implement-spec` 若建了草稿 PR 可能会顺手标为 ready for review，务必等 `/audit-tests` 与 `/accept` 通过后再标 ready）。
4. **审查前去噪** -> `/deslop`（`hstack`）：清理 AI 冗余代码、叙事废话注释、危险抑制与 AI 腔文案。
5. **静态双轴审查** -> `/code-review`（`matt`）：围绕 Standards 与 Spec 双轴审查 diff。若阶段 3 已走 `/implement` 或 `/implement-spec`，且 `/deslop` 只清除了注释、文案或死代码，则跳过重复全量审查直达 `6. Audit`；仅当 `/deslop` 做了结构重构或抑制根因修复时，跑增量 `/code-review <pre-deslop-sha>`。
6. **测试完备性审计** -> `/audit-tests`（`hstack`）：审计运行面匹配、测试反事实有效性、爆炸半径证据阶梯与性能 7 问。
7. **端到端实测验收** -> `/accept`（`hstack`），配合 `/setup-verify`（`hstack`）：产出裁决与 `PR Evidence Block`。
8. **PR 交付** -> `/pr`（`matt`，必要时配合 `/technical-writing`）：直接复用 `/accept` 的 `PR Evidence Block` 开 PR。
9. **人类同步简报** -> `/wrap-up`（`hstack`）：100 字以内大白话总结、待拍板清单与独立视角的 `Attention` 风险审计。
10. **复盘与进化** -> `/retro`（`matt`）+ `/reflect`（`hstack`），定期配合 `/improve-codebase-architecture`（`matt`）。

### 三条关键回环与反哺边
- **门禁 / CI / 风险回环边**：只要 `/code-review`、`/audit-tests`（`Must Fix` / `INSUFFICIENT` / `UNPROVEN`）、`/accept`（`FAIL` / 本地 `BLOCKED`）、`/wrap-up` 高危 `Attention` 旗标或 CI / PR 评审发现问题 -> 执行 **`/remediate`**（`hstack`）-> 按**证据失效矩阵**计算需要重跑的门禁 -> 从最早失效的那一关重新验证（同类问题最多 2 轮，防死循环）。若是跑过初次 `/code-review` 后的局部定点修复，直接过滤纯主观风格异味，按增量 `/code-review <pre-remediate-sha>` -> `/audit-tests` 恢复（绝不重跑全量 `/code-review <base>` 或全量 `/deslop`，防止陷入无限打磨循环）。
- **验证基建漂移环**：`/accept` 或 `/audit-tests` 发现本地验收指南过时或缺失 -> 执行 **`/setup-verify`**（`hstack` 维护或创建模式）-> 重跑 `/accept`。
- **长期进化反哺环**：把 `/wrap-up` 的 `Attention` 旗标、`/audit-tests` 的 `Follow-Up Leverage`、`/accept` 的 `Uncovered Scope` 与 `/deslop` 暂缓的约束固化建议 -> 喂给 **`/reflect`**（`hstack`）+ `/retro`（`matt`），直接升级技能、Lint、类型、测试与 `verify-<app>`，加固下一次开发循环。

## 全场景速查路由表（覆盖 `hstack` 全部 14 个技能 + `matt`）

| 当前处境 | 推荐下一步命令 | 来源 |
| :--- | :--- | :--- |
| 需求或提示词显得太浅、缺客观验收标准 | `/sharpen` | `hstack` |
| 想法还比较模糊、不知道业内专业叫法与关键边界 | `/reframe` | `hstack` |
| 准备改不太熟悉的老模块或存量代码 | `/how-why <目标>` | `hstack` |
| 准备把需求边界、术语表和 ADR 聊透对齐 | `/grill-with-docs` | `matt` |
| 遇到顽固或间歇性复现的疑难 Bug | `/diagnosing-bugs` | `matt` |
| 刚写完代码，diff 里有废话注释、兜底或 AI 腔 | `/deslop` | `hstack` |
| diff 已清理干净，准备做规范与需求双轴审查（若 `/implement` 已审且 `/deslop` 仅清注释/文案/死代码，跳过此步直达 `/audit-tests`） | `/code-review <基准>` | `matt` |
| 单测已绿，但担心虚绿、过度 mock、漏爆炸半径或性能测假了 | `/audit-tests` | `hstack` |
| 合并或发 PR 前需要真实运行态端到端验收证据 | `/accept` | `hstack` |
| 门禁不通过、CI 挂了、PR 被提评审意见或 `Attention` 标出高危风险 | `/remediate` | `hstack` |
| 每次验收都要反复教启动/驱动方式，或 `verify-*` 已过时 | `/setup-verify` | `hstack` |
| 编写或审查 README、RFC、技术文档或 PR 说明 | `/technical-writing` | `hstack` |
| 准备写 PR 描述并贴入 `/accept` 产出的实测证据 | `/pr` | `matt` |
| 阶段收尾或交接，需要大白话简报、待拍板清单与风险盯防 | `/wrap-up` | `hstack` |
| 本轮踩过坑、经历返工、留有 `Attention` 风险或仓库重复犯错 | `/reflect` 或 `/retro` | `hstack` / `matt` |
| 想用一条总命令按配方跑完半自动或全自动闭环 | `/hstack-mode` 或 `/hstack-auto-mode` | `hstack` |

## 按任务选择 7 套具名配方（不搞教条仪式）

| 配方（Recipe） | 推荐执行路径 |
| :--- | :--- |
| `Tiny Change` | `/implement`（或直接最小改动）-> 轻量 `/deslop` -> `/code-review` -> 目标命令/实跑校验 -> `/pr` / `/wrap-up` |
| `Investigation` | `/how-why` -> `/wrap-up`（全程只读，不改产品代码） |
| `Bug Fix` | `/how-why`（不熟时）-> `/diagnosing-bugs` -> 修复 + 回归测试 -> `/deslop` -> `/code-review` -> `/audit-tests` -> `/accept` -> `/pr` -> `/wrap-up` -> `/reflect`（若值得沉淀） |
| `Feature` | `/how-why` -> `/grill-with-docs` -> `/to-spec` + `/to-tickets`（大需求）-> `/implement`（`+ /tdd`）-> `/deslop` -> `/code-review` -> `/audit-tests` -> `/accept` -> `/pr` -> `/wrap-up` -> `/reflect` |
| `Refactoring` | `/how-why` -> 钉死当前行为 -> 先减后加 -> 分步迁移 -> `/deslop` -> `/code-review` -> `/audit-tests` -> `/accept` -> `/pr` -> `/wrap-up` |
| `Performance` | `/how-why` -> 剖析瓶颈与基线 -> 优化 -> `/deslop` -> `/code-review` -> `/audit-tests`（强制过性能 7 问）-> `/accept` -> `/pr` -> `/wrap-up` |
| `Docs / Verify Setup` | 文档：核实仓库真实路径 -> `/technical-writing` -> `/deslop`（散文）-> `/wrap-up`。验收基建：`/setup-verify` -> `/accept` |

若 `Build` 阶段已走 `/implement` 或 `/implement-spec`（末尾自带 `/code-review`），之后仍需运行 `/deslop`；若本次去噪仅清理注释、文案或死代码，可跳过重复全量 `/code-review` 直达 `/audit-tests`（若 `/deslop` 动了结构重构或抑制修复，则补跑增量 `/code-review <pre-deslop-sha>`）。

## 未安装 `mattpocock/skills` 时的独立兜底

即使用户只装了 `hstack`，闭环也不会断链：
- 缺 `/grill-with-docs`：直接按需求与源码把目标、边界、数据结构和边缘态对齐（有 `GLOSSARY.md`/ADR 则同步更新）。
- 缺 `/diagnosing-bugs`：先在真实运行面拿到必红复现，用运行态证据二分查根因，连败两次直接测共享前提。
- 缺 `/tdd` 或 `/implement`：围绕公共边界按“失败行为测试 -> 最小实现 -> 变绿”的小垂直切片开发。
- 缺 `/code-review`：拉起**全新上下文窗口**的只读 subagent，对 `git diff <base>...HEAD` 做 Standards + Spec 双轴审查。
- 缺 `/pr` 或 `/retro`：用 `/technical-writing` + `/accept` 的 `PR Evidence Block` 写 PR，用 `/reflect` 做复盘与防错固化。

## 阶段边界与中途续跑

当上下文接近有效区间上限或任务跨会话推进时，在阶段边界明确做出切换选择（`Continue`、`/clear`、`/compact`、`/handoff` 或将重度读取/审查丢给 `Subagent`），并在暂停前留下紧凑的 **Resume State**（目标与配方 | 当前阶段 | 已过门禁与证据 | 未决问题或阻塞 | 下一步动作）。

## 输出格式

指出用户当前所处的配方与闭环阶段，给出最推荐的下一条 slash command（包括必要时应触发的 `/remediate` 或 `/setup-verify` 回环），并附上一行可直接粘贴触发的简短提示词。
