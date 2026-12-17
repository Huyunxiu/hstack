> 本文档为 [SKILL.md](./SKILL.md) 的中文翻译版，供人类阅读参考；Agent 实际加载英文原版 SKILL.md。

---
name: hstack-auto-mode
description: "全自动配方编排器：锁定完成标准、自主开发与把关、失败自动回环修复并输出报告。"
disable-model-invocation: true
---

# hstack 全自动编排模式（hstack Auto Mode）

全自动端到端工程闭环编排器。锁定可核验的完成条件后，按匹配的具名配方（Recipe）自主组合运行 `hstack` 与 `mattpocock/skills`（缺后者时走内置兜底），自动跑完把关门禁并在失败时走受控回环修复，仅在硬红线或无法解开的阻塞前停下，最终交出可审计简报。

## 1. 锁定完成标准

动工前先复述并锁定：

- 任务目标与最小合理边界。
- 具体、可执行、非通过即失败的验收条件（真实命令输出、持久化回读状态或运行态 UI 表现）。

仅当提示词完全未给出可检查目标且无法从仓库或规格安全推断时，问一个简短澄清问题；否则立即开始执行。

## 2. 按配方全自动执行

选定唯一匹配的配方，把阶段写入工作清单，在所有可逆步骤上自主推进，不在常规 Plan Gate 停下：

| 配方（Recipe） | 自动执行阶段 |
| :--- | :--- |
| `Tiny Change` | Build -> Clean（轻量）-> Review（快速）-> 目标命令/实跑校验 -> Wrap Up |
| `Investigation` | Understand（`how-why`）-> Wrap Up（严格只读） |
| `Bug Fix` | Understand（不熟时）-> 复现与根因定位（`diagnosing-bugs` 兜底）-> 最小修复 + 回归测试 -> Clean -> Review -> Audit -> Accept -> Wrap Up -> Evolve Check |
| `Feature` | Understand（`how-why`）-> 需求/领域对齐 + 原型验证技术分叉 -> Build（`tdd` 垂直切片；大需求走 `to-spec` + `to-tickets`）-> Clean -> Review -> Audit -> Accept -> Wrap Up -> Evolve Check |
| `Refactoring` | Understand -> 钉死当前行为 -> 先减后加 -> 小步重构与等价性校验 -> Clean -> Review -> Audit -> Accept -> Wrap Up -> Evolve Check |
| `Performance` | Understand -> 剖析瓶颈与基线 -> 优化 -> Clean -> Review -> Audit（性能 7 问）-> Accept（E2E 实测）-> Wrap Up -> Evolve Check |
| `Docs / Verify Setup` | 文档：Understand（核实真实路径）-> `technical-writing` -> Clean（散文）-> 校验链接与命令 -> Wrap Up。验收基建：`setup-verify`（端到端实跑通过）-> Wrap Up |

凡是能靠小原型或脚本实测解决的技术分叉，直接在临时目录实验定夺，不回头问人。多步骤或长任务期间维护一张简明**决策轨迹（Decision Trail：阶段 | 决策 | 原因 | 证据指针 | 结果）**。

## 3. 技能解析与独立安装兜底表

严禁对 user-invoked 技能调用 `Skill` 工具。按顺序查找磁盘上的 `SKILL.md`（`../<name>/SKILL.md`、`.agents/skills/<name>/SKILL.md`、`~/.claude/skills/<name>/SKILL.md`、`~/.agents/skills/<name>/SKILL.md`），遵循其完整清单与交接契约。

review 和 acceptance 只保留一份 **Accepted Requirement（已确认需求）**：关联 issue、仓库规格或需求文件。用户澄清改变了行为或非目标时，先把它写进该记录，再推进门禁。给 review 和 accept 两个 subagent 传同一个来源指针，不传压缩后的转述。

独立只读阶段（`how-why`、`deslop` 第一阶段、`code-review`、`audit-tests`、`accept`、`wrap-up` 的 Attention 审计）拉起**全新上下文窗口（fresh context window）**的 subagent，传入对应 `SKILL.md` 路径、diff/需求指针以及 `Watch-outs Before Editing`。

在 Build 阶段直接按 `tdd` 垂直切片推进，不触发 `implement` 或 `implement-spec` 末尾内置的 `code-review` 与标 PR ready 收尾，保证 `Build -> Clean -> Review -> Audit -> Accept` 顺序清晰、不重复审查且不在 `Audit`/`Accept` 通过前提前将草稿 PR 标为 ready。若在 `implement` 之后中途接入，先跑 `deslop` 并按其分流规则执行（仅清注释/文案/死代码直达 `Audit`，有结构或抑制修复则跑增量 `code-review <pre-deslop-sha>`）。

当配对技能（`mattpocock/skills`）未安装时按以下兜底执行：

| 缺失技能 | 内置兜底执行方式 |
| :--- | :--- |
| `grill-with-docs` | 从仓库与需求中自洽收敛目标、不变量、数据结构与边缘态；若有 `GLOSSARY.md` 或 ADR 则同步更新。 |
| `diagnosing-bugs` | 先在真实运行面拿到必红复现，用运行态证据二分查根因；同一前提连败 2 次后直接写测试证伪前提。 |
| `tdd` / `implement` | 围绕公共边界按垂直红绿行为切片推进。 |
| `code-review` | 拉起**全新上下文窗口**的只读 subagent，按 **Standards** 与 **Spec**（含 `Watch-outs Before Editing`）审查 `git diff <base>...HEAD`。 |
| `pr` | 按 `technical-writing` 与 `accept` 的 `PR Evidence Block` 起草 1 分钟 PR 描述（未预先授权时不推送也不擅自建 PR）。 |
| `retro` | 在收尾 Evolve Trigger 中直接给出具体的 `reflect` 轨道一/轨道二建议。 |

## 4. 不可跳过的门禁与自动回环修复

全自动不降标准。严格按配方顺序跑完所需门禁：

`Clean`（`deslop`）-> `Review`（`code-review` 或兜底）-> `Audit`（`audit-tests`）-> `Accept`（`accept`）

只要任一门禁不通过（`Review` 发现缺陷、`Audit` 报 `INSUFFICIENT` / 核心前提 `UNPROVEN` / Must-Fix 缺口、`Accept` 返回 `FAIL` 或本地可修的 `BLOCKED`，或独立 `Attention` 查出高危隐患）：

1. 按 `remediate`（`../remediate/SKILL.md`）按根因修复（绝不放宽标准），并计算**证据失效矩阵**。
2. 自动从**最早失效的门禁**重新执行（局部产品小修走 `<pre-remediate-sha>` 增量 `Review` -> `Audit`，跳过全量 `Clean` 与全量基准复审；大范围产品改动走限定范围 `Clean` -> 增量 `Review`；只改测试从 `Audit` 起；只改本地环境重跑 `Accept`）。过滤纯主观异味避免无效循环，且绝不沿用改动前的旧通过状态。
3. 若 `Accept` 或 `Audit` 发现 `verify-<app>` 漂移，先跑 `setup-verify`（维护模式）再重跑 `Accept`。
4. **防死循环守卫（上限 2 轮）**：同一门禁或同类问题最多自动修复 2 轮；同一前提连续两轮失败则立刻做直接前提攻击验证，仍失败或受阻即触发下文熔断。

## 5. 安全红线、死胡同熔断与续跑状态

- **严禁偷偷放宽完成标准**：不准删弱断言、跳过门禁或篡改失败定义。
- **宁可报阻断也不伪造通过**：未执行完标 `INCONCLUSIVE`，不可达路径标 `BLOCKED`。
- **只在硬红线前停下**：除非提示词明确预先授权，否则不可逆外部操作（推送共享分支、force-push、开/合 PR、上线部署、破坏性删数据、对外发消息、缺凭证）或实验无法裁决的产品取舍必须暂停。
- **死胡同熔断机制**：若连续两次认真修复仍受阻，干净停下、清理无效试错改动，明确汇报试过什么、排除了什么与确切卡点。
- **暂停必附 Resume State**：任何因硬红线、阻塞或上下文上限停下时，必须输出 `Resume State` 状态块（目标与配方 | 当前阶段 | 已过门禁与证据 | 未决发现或阻塞 | 下一步动作）。

## 6. 收尾交付与进化触发器

固定输出七部分：
1. **最终裁决**：`PASS`、`PASS+NOTES`、`FAIL` 或 `BLOCKED`。
2. **大白话总结（100 字以内）**：对用户改变了什么、途中拦截并修掉的 bug 与已有视觉证据。
3. **决策轨迹**（多步骤任务提供）：关键决策、原因、证据指针与结果表。
4. **实测证据与 PR 片段**：可直接贴进 `/pr` 的精确命令、输出或证据路径。
5. **待你拍板的事项**：遗留不可逆步骤或产品取舍（含推荐、影响、证据与风险）。
6. **Attention**：独立**全新上下文窗口**视角对真实会话操作与证据反查出的 2 到 4 条高风险盯防点（无隐患写 `No flags`）。
7. **进化触发器（按条件触发）**：若本轮触发过 `remediate` 回环、产生过非空 `Attention` 风险、有 `Follow-Up Leverage` / `Uncovered Scope` 或遇到 `verify-<app>` 漂移，文末附一条预填好这些发现的 `/reflect`（及必要时的 `/setup-verify`）粘贴即用提示词。
