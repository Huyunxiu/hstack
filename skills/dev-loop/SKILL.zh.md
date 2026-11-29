> 本文档为 [SKILL.md](./SKILL.md) 的中文翻译版，供人类阅读参考；Agent 实际加载英文原版 SKILL.md。

---
name: dev-loop
description: "Matt + hstack 联合工程闭环路由器，按当前所处阶段推荐下一步技能。"
disable-model-invocation: true
---

# 工程闭环总控路由（Dev Loop）

将当前开发处境路由到 `mattpocock/skills` 与 `hstack` 组成的最合适下一步。

这是一个**路由器**：先判断用户当前所处阶段，必要时先阅读目标技能的 `SKILL.md` 再给出建议，最后明确告诉用户下一步该敲哪个 slash command。路由器本身不直接通过工具强行调用其他 user-invoked 技能，而是把精确命令和可直接发送的提示词交给你拍板触发。

## 三种总入口模式

- **`/dev-loop`**：手动分步路由器（只告诉你下一步该跑哪个技能，由你手动触发每一步）。
- **`/hstack-mode`**：人工把关编排模式（自动匹配 Playbook，在方案确认门暂停等你拍板，确认后一路推进开发与实证验收）。
- **`/hstack-auto-mode`**：全自动端到端编排模式（锁定可检查完成标准后自主走完整个闭环，只在硬阻塞或不可逆操作前暂停）。

## 完整闭环地图（`mattpocock/skills` + `hstack`）

这个顺序只是本技能目录下 `recipes/full-loop.json` 的一条配方，不是强制要求。下面每个技能都能单独跑；配方只决定顺序和退出条件。技能契约见 `docs/skill-contracts.md`。

1. **摸清存量代码** -> `/how-why`（`hstack`）：在动手改不熟悉的老代码前，只读理清现状机制与历史动机。
2. **对齐需求与领域语言** -> `/grill-with-docs`（`matt`）；超大模糊工程用 `/wayfinder`，需要跑代码验证设计用 `/prototype`，外部一手资料调研用 `/research`。
3. **拆解与实现** -> `/to-spec` -> `/to-tickets` -> `/implement` 或 `/implement-spec` 配合 `/tdd`（`matt`）。疑难杂症走 `/diagnosing-bugs`（`matt`）。
4. **审查前去噪** -> `/deslop`（`hstack`）：清掉 AI 冗余代码、叙事废话注释、危险类型抑制与文案 AI 腔。
5. **静态双轴审查** -> `/code-review`（`matt`）：从 Standards 与 Spec 两条轴静态审查 diff。
6. **测试完备性审计** -> `/audit-tests`（`hstack`）：查运行面匹配、测试防错有效性、爆炸半径证据阶梯与性能 7 问。
7. **独立端到端验收** -> `/accept`（`hstack`），长期项目可配合 `/setup-verify`（`hstack`）生成并维护可复用的本地验收指南。
8. **PR 交付** -> `/pr`（`matt`）：直接复用 `/accept` 产出的实证 Evidence 写进 PR 描述。
9. **人类同步简报** -> `/wrap-up`（`hstack`）：1 分钟大白话同步结果、待拍板清单与独立 Attention 风险盯防。
10. **复盘与长期进化** -> `/retro`（`matt`）+ `/reflect`（`hstack`），定期配合 `/improve-codebase-architecture`（`matt`）。

## 问题回流（Loop-back）

`/code-review`、`/audit-tests`、`/accept` 都是只读的：只交发现，不动手修。当某条发现需要改代码时，跑 `/remediate`（`hstack`）。它会为每条发现给出处置结论，把修复派给全新上下文，用发现自己的检查逐条验证，并把上一份 diff 上的所有门禁裁决全部作废。不要照着审查报告直接打补丁，然后只重跑失败的那一道门禁。

转交给 `/code-review` 时，必须带上 fixed point 和 spec 位置，例如「对 `docs/specs/export.md` 跑 `/code-review main`」。不给 spec 时，Spec 轴会退化成 `no spec available`，只剩 Standards 轴在查。

## 配方

配方是对技能的一种可选排序；每个技能仍然能单独跑。

| 配方 | 何时用 |
| :--- | :--- |
| `full-loop` | 新功能，从入口到 PR |
| `build-and-ship` | spec 已定；唯一能全自动跑到交付的路径 |
| `hotfix` | 有复现的缺陷，不写 spec |
| `review-only` | 只审 diff，不动代码 |
| `audit-only` | 只查测试，不动生产代码 |
| `close-the-loop` | PR 之后：合并、合并后冒烟、收尾、复盘 |

`/hstack-mode <配方>` 带计划门地执行；`/hstack-auto-mode <配方>` 只跑标了 `auto: true` 的。配方文件就在本技能目录的 `recipes/` 下，每个文件写明步骤与退出条件。

## 场景速查路由表

| 当前场景 | 推荐下一步命令 | 来源 |
| :--- | :--- | :--- |
| 准备改不太熟悉的老模块 / 存量代码 | `/how-why <目标>` | `hstack` |
| 启动新功能或把模糊想法聊透 | `/grill-with-docs` | `matt` |
| 遇到顽固或间歇性复现的疑难 Bug | `/diagnosing-bugs` | `matt` |
| 刚写完实现，觉得 diff 啰嗦或注释太多 | `/deslop` | `hstack` |
| diff 已清理，准备审规范与需求匹配度 | `/code-review <基准>` | `matt` |
| 单测已绿，但担心假绿、过度 mock 或漏爆炸半径 | `/audit-tests` | `hstack` |
| 审查、审计或验收报出需要改代码的问题 | `/remediate` | `hstack` |
| 想按固定组合跑，而不是逐步挑技能 | `/hstack-mode <配方>` | `hstack` |
| 合并或发 PR 前需要真实运行态端到端验收 | `/accept` | `hstack` |
| 每次验收都要重复教 AI 怎么启动、造数据和操作应用 | `/setup-verify` | `hstack` |
| 准备写 PR 描述并贴上实测证据 | `/pr` | `matt` |
| 阶段完成或交接，想看大白话总结、待拍板项和风险盲区 | `/wrap-up` | `hstack` |
| 本次踩了坑，或同一类错在仓库里反复出现 | `/retro` 或 `/reflect` | `matt` / `hstack` |

## 独立思考与写作辅助

- **`/sharpen`**（`hstack`）：觉得自己的需求/提示词写得偏浅时，先按专家标准把任务做深再动工。
- **`/reframe`**（`hstack`）：想法还偏模糊、不知道业内标准叫法时，在 `/grill-with-docs` 之前先挖出专家术语与跨领域类比。
- **`/technical-writing`**（`hstack`）：编写或审查 README、RFC、技术文档或 PR 说明时使用。

## 按改动量级裁剪流程（不搞教条仪式）

- **极小且孤立的改动**（改错别字、单点明显修复且已有便宜单测）：`/implement` -> `/code-review` -> `/accept`（或直接跑对应真实命令）-> `/pr`。可跳过 `/how-why`、`/to-spec` 与 `/setup-verify`。
- **常规功能或存量模块中等修复**：`/how-why`（若不熟）-> `/grill-with-docs` -> `/implement` -> `/deslop` -> `/code-review` -> `/audit-tests` -> `/accept` -> `/pr` -> `/wrap-up`。
- **跨会话或高风险核心改动**：走 `/to-spec` + `/to-tickets`，先配一次 `/setup-verify`，完整跑通全流程，并在收尾时跑 `/reflect` 把教训锁进仓库护栏。

## 输出格式

指出用户当前正处在闭环的第几步，给出最推荐的下一条 slash command（如有必要附一个备选分支），并提供一行可直接粘贴触发的简短提示词。
