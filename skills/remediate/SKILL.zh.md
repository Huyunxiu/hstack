> 本文档为 [SKILL.md](./SKILL.md) 的中文翻译版，供人类阅读参考；Agent 实际加载英文原版 SKILL.md。

---
name: remediate
description: "对代码审查、测试审计、端到端验收、Attention 风险或 CI/PR 评审发现的问题做根因修复，并计算失效证据与重验起点。"
disable-model-invocation: true
---

# Remediate

在任何只读门禁或评审失败后闭合开发环路：按根因修复确认问题、拒绝放宽验收标准，并精确判定哪些既有验证证据已经失效、需要从哪一步重新验证。

## 可接收的问题来源

- `/code-review`（Standards 或 Spec 维度发现的问题）
- `/audit-tests`（`Must Fix Before Merge` 项或 `UNPROVEN` 核心安全前提）
- `/accept`（`FAIL` 缺陷或本地可解的 `BLOCKED` 项）
- `/wrap-up`（合入前必须处理的高危 `Attention` 风险旗标）
- CI 失败与 PR 评审/机器人评论

## 核心规则

1. **按根因修复**：直击底层缺陷、测试盲区或边界缺失。绝不放宽断言、降低验收标准、静默类型/Lint 检查，或为不可能状态打症状补丁。
2. **把已确认的澄清写回需求**：用户解决 `Spec or Design Ambiguity` 后，在恢复 review 或 acceptance 前，把商定的行为与非目标写进 **Accepted Requirement**（关联 issue、仓库规格或需求文件）。传给下一道门禁的是该记录，不用聊天摘要或转述 prompt。
3. **延续既有约束**：遵守 `/how-why` 给出的 `Watch-outs Before Editing`（若有），改动范围严格限定在已确认的问题上。
4. **重试上限与前提攻击（Premise Attack）**：同一门禁或同类问题最多允许 2 轮修复。若连续两次基于同一前提修复仍失败，立刻停止打补丁，把共享前提写下来直接用最小脚本验证；若前提不成立或仍受阻，干净停下并升级交由人类决策。

## 执行步骤

### 1. 逐项定性分流

动手修改前，将每条发现归入以下六类之一：

- **`Product Defect`（产品缺陷）**：真实 bug、错误行为或未满足需求 -> 实施最小根因修复，并补上聚焦行为的回归测试。
- **`Missing or Weak Test`（测试缺失或虚绿）**：虚绿测试、同义反复断言、过度 mock 或未覆盖的爆炸半径契约 -> 新增/收紧行为测试或可执行 L4 脚本。
- **`Spec or Design Ambiguity`（需求或设计歧义）**：需求冲突，或无法靠实验决断的产品/UX 权衡 -> 停止并升级给人类（或回到需求对齐），不要凭空猜测。
- **`Environment or Prerequisite Blocker`（环境或前提阻塞）**：运行的是旧构建、缺本地种子数据/环境变量，或 `verify-<app>` 指南已过时 -> 修复本地环境，或将指南漂移路由到 `/setup-verify`（Maintain Mode）；外部凭证/权限缺失则上报升级。
- **`Base Defect (main or another branch)`（基线缺陷）**：失败的检查在基线分支上就已经坏了，或坏在本分支只是合并进来的另一分支上 -> 不要在本分支里补。先与该基线上同一检查的近期运行结果对照确认，再在其自己的 PR 里修基线，最后 rebase。
- **`Non-Blocking Note or Disputed Comment`（非阻塞建议或误报评论）**：低价值风格挑刺、未触发真实缺陷或硬规范违例的主观 `/code-review` 异味（judgement call），或误判的评审/机器人评论 -> 给出具体 `file:line` 或运行态证据明确说明不改的原因，不要为此再开新一轮修复循环。

### 2. 实施修复与局部校验

- 针对确认的 `Product Defect`、`Missing or Weak Test` 及本地 `Environment or Prerequisite Blocker` 做最小必要修改。
- 面对失败的 CI 检查，先下载本次运行的产物，读失败自带的页面快照或 trace；可访问名或控件位置漂移只在那里看得见，日志行里看不出来。
- 重跑类型检查、Lint、受影响行为测试以及原失败复现命令（如有），确认本轮处理项已局部通过。

### 3. 计算证据失效矩阵（强制）

根据本轮实际改动的文件类别，判定哪些前置门禁证据已失效：

| 实际改动范围 | 失效的门禁 | 最早重跑起点 |
| :--- | :--- | :--- |
| 局部产品修复（在跑过初次 `/code-review` 含 `/implement` 内置审查后的定点小修） | `Review`（仅增量 `/code-review <pre-remediate-sha>`）、`Audit`（`/audit-tests`）、`Accept`（`/accept`） | 增量 `/code-review <pre-remediate-sha>` -> `/deslop`（本轮尚未清理时最后扫一次）-> `/audit-tests`（绝不把 `/deslop` 夹进每轮 `cr <-> remediate` 中间，且绝不重审整条基准分支 diff） |
| 大范围产品代码改动（新建模块、重写或跨多文件重构） | `Clean`（限定修复 diff 的 `/deslop`）、`Review`（增量 `/code-review <pre-remediate-sha>`）、`Audit`（`/audit-tests`）、`Accept`（`/accept`） | 从限定范围的 `/deslop` 开始 -> 增量 `/code-review <pre-remediate-sha>` |
| 仅修改了测试文件 | `Audit`（`/audit-tests`）；若改了运行时 fixture 或 harness，则同时失效 `Accept` | 直接从 `Audit` 开始（仅必要时轻清所改测试文件）；绝不回头重跑 `/code-review` |
| 仅修改了文档或 PR 文案 | `Clean`（散文去噪）、`Review`（文档审查）；若改动了可执行命令或操作指南，则同时失效 `Accept` | 从 `Clean`（散文）-> `Review` 开始 |
| 仅修改了本地 `verify-<app>` 指南 | 仅原验收指南实证失效 | 运行 `/setup-verify`（Maintain Mode）-> `Accept` |
| 仅调整了环境或前提（仓库零改动） | 原受阻或过期的实测运行态结果 | 仅重跑 `Accept`（`/accept`） |
| 基线分支发生移动（rebase，或合并了 `main`） | 仅 CI 检查 | 先 rebase 到基线再推送；PR 检查跑的是合并提交 |

**防死循环规则（Anti-Loop Rule）**：在 `/remediate` 修复之后，绝不要重跑全量 `/code-review <base>`（全新上下文 subagent 反复看整条分支的未改动行会不断挑出新的主观异味，导致无限打磨死循环），也不要把 `/deslop` 夹在每一轮 `cr <-> remediate` 中间（等 CR 收敛后、进 `/audit-tests` 前集中扫一次即可）。后续复审一律把基准限定在 `<pre-remediate-sha>`；一旦 Spec 缺陷与硬规范违例清零，立刻拒绝纯主观异味并推进到 `/audit-tests`；同一类问题达 `2/2` 时停下核对 `Accepted Requirement` 或做前提攻击测试，绝不开第 3 轮。

## 输出格式（`Remediation Report`）

1. **问题处理表（Findings Table）**：问题 | 来源 | 分类 | 已采取的修复或有证据支撑的拒绝原因 | 验证输出。
2. **变更文件清单（Files Changed）**：按产品代码 / 测试 / 文档 / 验证指南 / 无改动分组列出。
3. **失效门禁与重跑起点（Invalidated Gates & Re-run Entry Point）**：按矩阵写清失效门禁与唯一恢复起点。
4. **轮次计数与升级项（Round Counter & Escalations）**：当前轮次（按门禁/问题类计为 `1/2` 或 `2/2`）、前提攻击结果，以及需要人类决策或外部权限的阻塞项。
5. **下一步建议（Recommended Next Step）**：点明对应 `Re-run Entry Point` 的精确 slash command（若同一前提 `Round Counter` 达 `2/2` 或仍存外部/需求阻塞则推荐 `/wrap-up`），并附带一行指明精确 `<pre-remediate-sha>`、改动文件或待增量复核检查项的粘贴即用提示词。

## 交接契约

- **消费输入（Consumes）**：来自 `/code-review`、`/audit-tests`、`/accept`、`/wrap-up` 高危 `Attention` 旗标、CI 或 PR 评审的问题清单，以及 `/how-why` 的 `Watch-outs Before Editing`（若有）。
- **产出结果（Produces）**：包含 `Invalidated Gates` 与 `Re-run Entry Point` 的 `Remediation Report`。
- **下一步（Next）**：从报告指定的 `Re-run Entry Point` 恢复闭环；若同一前提的 `Round Counter` 达到 `2/2` 或仍存在外部/需求阻塞，停止并交给 `/wrap-up` 汇报给人类。
