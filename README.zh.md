# hstack

> English: [README.md](./README.md)

个人 Agent Skills 工具集，定位为配合 [`mattpocock/skills`](https://github.com/mattpocock/skills) 使用，补齐从“理解老代码”到“实证验收、交付简报与闭环进化”的后半程拼图。

**完全自包含**：所有检查清单、证据阶梯与验收流程均已内联在各技能中，不依赖安装 `pstack`。

## 三种总入口模式

| 命令 | 风格 | 适用场景 | 示例 |
| :--- | :--- | :--- | :--- |
| `/dev-loop` | 手动分步路由器 | 你想掌控节奏，在 7 套配方、正向步骤与失败回环之间问“下一步跑哪个” | `/dev-loop 我刚改完代码，接下来跑哪个？` |
| `/hstack-mode` | 人工把关配方编排器 | 自动匹配配方、在 Plan Gate 停下等你确认，之后跑通门禁与回环修复 | `/hstack-mode 给导出接口加 --json，文本输出保持字节一致` |
| `/hstack-auto-mode` | 全自动配方编排器 | 给出可核验完成条件后自主走完开发、门禁与受控回环修复直到实测验收 | `/hstack-auto-mode 修复重试重复写入 bug 并用真实样例实测证明` |

## 完整开发闭环（`mattpocock/skills` + `hstack`）

```text
  ┌───────────────────────────── 长期进化反哺环 ─────────────────────────────┐
  ▼                                                                          │
[0. 破局思考]   /sharpen | /reframe (hstack, 可选)                           │
  │                                                                          │
  ▼                                                                          │
[1. 理解现状]   /how-why (hstack) -> 产出 Watch-outs Before Editing          │
  │                                                                          │
  ▼                                                                          │
[2. 需求对齐]   /grill-with-docs (matt 或兜底) (+ /wayfinder /prototype)     │
  │             [/hstack-mode 在此停于 Plan Gate 等待确认]                   │
  ▼                                                                          │
[3. 拆解开发]   /to-spec -> /to-tickets -> /implement + /tdd (或内置兜底)    │
  │             (疑难 Bug 走 /diagnosing-bugs)                               │
  │                                                                          │
  │   ┌─────── 门禁 / CI / 风险回环边 (/remediate，同类上限 2 轮) ────────┐  │
  ▼   ▼        按改动文件判定失效门禁 -> 从最早失效的那一关重跑           │  │
[4. 去噪清理]   /deslop (hstack)                                          │  │
  │                                                                       │  │
  ▼                                                                       │  │
[5. 静态审查]   /code-review (matt 或独立窗口双轴兜底) ───────────────────┤  │
  │                                                                       │  │
  ▼                                                                       │  │
[6. 测试审计]   /audit-tests (hstack) ────────────────────────────────────┤  │
  │               └── Follow-Up Leverage ──┐                              │  │
  ▼                                        ▼                              │  │
[7. 端到端验收] /accept (hstack) <── /setup-verify (hstack，漂移维护环) ──┤  │
  │               └── PR Evidence Block                                   │  │
  ▼                                                                       │  │
[8. PR 交付]    /pr (matt 或 /technical-writing 兜底) ────────────────────┤  │
  │                                                                       │  │
  ▼                                                                       │  │
[9. 收尾简报]   /wrap-up (hstack) -> <100字总结 + 待拍板 + Attention ─────┘  │
  │                                                                          │
  ▼                                                                          │
[10. 复盘进化]  /reflect (hstack) + /retro (matt) ───────────────────────────┘
                把 Attention 风险、Uncovered Scope 与 Follow-Up Leverage
                沉淀进 skills、Lint、类型检查、行为测试与 verify-<app>
```

**Accepted Requirement（已确认需求）**：用户澄清改变了行为或非目标时，写进关联 issue 或仓库规格。`/code-review` 和 `/accept` 使用该记录作为需求来源，不用聊天摘要或转述 prompt。

**7 套具名配方**：`Tiny Change`、`Investigation`、`Bug Fix`、`Feature`、`Refactoring`、`Performance`、`Docs / Verify Setup`。`/hstack-mode` 与 `/hstack-auto-mode` 会直接按磁盘路径组合兄弟技能，并在未安装 `mattpocock/skills` 时自动启用内置兜底路径，单装 `hstack` 也能完整闭环。

> **走 `/implement` 或 `/implement-spec` 后的分流捷径**：这两个 `mattpocock/skills` 命令末尾已内置一次 `code-review`。跑完它们后仍需运行 `/deslop` 清理，若仅清除了注释、AI 腔文案或死代码，可跳过重复全量 `/code-review` 直达 `/audit-tests`（仅当 `/deslop` 做了结构重构或抑制修复时补跑增量 `/code-review <pre-deslop-sha>`）。编排器（`/hstack-mode`、`/hstack-auto-mode`）则直接按 `/tdd` 切片推进，避免重复审查。

## 技能清单

每个技能目录均包含英文原版 `SKILL.md`（供 Agent 实际加载）与中文翻译版 `SKILL.zh.md`（供人类对照阅读），且全部设为 User-invoked（仅由你手动输入 `/技能名` 触发，零常驻上下文开销，也不会干扰 `mattpocock/skills` 的自动触发）。

| 技能 | 所在环节 | 一句话说明 | 英文原版 | 中文版 |
| :--- | :--- | :--- | :--- | :--- |
| `/how-why` | 动手前 | 只读梳理代码运行机制（How）与 Git/PR 历史动机（Why） | [SKILL.md](skills/how-why/SKILL.md) | [SKILL.zh.md](skills/how-why/SKILL.zh.md) |
| `/deslop` | 审查前 | 清理 AI 冗余代码、叙事废话注释、危险类型抑制与文档 AI 腔 | [SKILL.md](skills/deslop/SKILL.md) | [SKILL.zh.md](skills/deslop/SKILL.zh.md) |
| `/audit-tests` | 审查后 | 审计运行面匹配度、测试防错能力、爆炸半径证据阶梯与性能基准 | [SKILL.md](skills/audit-tests/SKILL.md) | [SKILL.zh.md](skills/audit-tests/SKILL.zh.md) |
| `/accept` | 发 PR 前 | 独立用户视角端到端实测验收，输出裁决与可直接贴进 PR 的证据 | [SKILL.md](skills/accept/SKILL.md) | [SKILL.zh.md](skills/accept/SKILL.zh.md) |
| `/remediate` | 门禁回环 | 对门禁/CI/PR 评审发现按根因修复，并计算失效门禁与重验起点 | [SKILL.md](skills/remediate/SKILL.md) | [SKILL.zh.md](skills/remediate/SKILL.zh.md) |
| `/setup-verify` | 项目初始化 / 维护 | 为当前仓库生成并实跑验证本地 `verify-<app>` 验收指南与功能地图 | [SKILL.md](skills/setup-verify/SKILL.md) | [SKILL.zh.md](skills/setup-verify/SKILL.zh.md) |
| `/wrap-up` | 任务收尾 | 大白话结果简报、待你拍板的决策清单，以及过程风险 Attention 审计 | [SKILL.md](skills/wrap-up/SKILL.md) | [SKILL.zh.md](skills/wrap-up/SKILL.zh.md) |
| `/reflect` | 复盘进化 | 提炼可跨 6 个月的会话教训反哺 skills，并用硬检查锁死重复错误 | [SKILL.md](skills/reflect/SKILL.md) | [SKILL.zh.md](skills/reflect/SKILL.zh.md) |
| `/sharpen` | 独立思考辅助 | 在不扩大范围的前提下把任务打磨得更深，并重写提示词 | [SKILL.md](skills/sharpen/SKILL.md) | [SKILL.zh.md](skills/sharpen/SKILL.zh.md) |
| `/reframe` | 独立思考辅助 | 提炼问题的专家术语与相邻领域类比，并用专业术语重写需求 | [SKILL.md](skills/reframe/SKILL.md) | [SKILL.zh.md](skills/reframe/SKILL.zh.md) |
| `/technical-writing` | 写作与交付 | 按 Diataxis、Google 风格、STE 与去 AI 腔标准写或审技术文档与 PR | [SKILL.md](skills/technical-writing/SKILL.md) | [SKILL.zh.md](skills/technical-writing/SKILL.zh.md) |
| `/dev-loop` | 闭环总控 | 映射全阶段、回环边、7 套配方与独立兜底的闭环路由器 | [SKILL.md](skills/dev-loop/SKILL.md) | [SKILL.zh.md](skills/dev-loop/SKILL.zh.md) |
| `/hstack-mode` | 总控编排 | 人工把关配方编排器（Plan Gate 确认、门禁与回环修复、跨会话续跑状态） | [SKILL.md](skills/hstack-mode/SKILL.md) | [SKILL.zh.md](skills/hstack-mode/SKILL.zh.md) |
| `/hstack-auto-mode` | 总控编排 | 全自动配方编排器（锁定目标、决策轨迹、门禁自动回环修复与实证汇报） | [SKILL.md](skills/hstack-auto-mode/SKILL.md) | [SKILL.zh.md](skills/hstack-auto-mode/SKILL.zh.md) |

## 安装与更新

### 方式一：`npx skills`（最通用，推荐大多数 Agent 使用）

```bash
# 交互式安装全部或指定技能
npx skills@latest add Huyunxiu/hstack

# 安装到指定 Agent（如 claude-code、codex、cursor 等）
npx skills@latest add Huyunxiu/hstack -a claude-code

# 只安装指定几个技能
npx skills@latest add Huyunxiu/hstack --skill audit-tests --skill accept

# 后续更新
npx skills@latest update
```

### 方式二：Plugin 插件市场安装（Claude Code & Codex）

**Claude Code**

```bash
claude plugin marketplace add Huyunxiu/hstack
claude plugin install hstack@hstack
```

**Codex**

```bash
codex plugin marketplace add Huyunxiu/hstack
codex plugin add hstack@hstack
```

### 方式三：本地可编辑软链（`link-skills.sh`）

克隆本仓库后运行软链脚本，默认链接到 `~/.claude/skills` 与 `~/.agents/skills`，也可以通过 `--dest`（可重复传入）指定自定义目标目录：

```bash
# 先预览将要创建的软链，不修改磁盘
./scripts/link-skills.sh --dry-run

# 创建软链到默认目录（遇同名非本仓库技能会自动跳过并警告；如需覆盖加 --force）
./scripts/link-skills.sh

# 指定一个或多个自定义目标目录（不再链接到默认目录）
./scripts/link-skills.sh --dest ~/.cursor/skills
./scripts/link-skills.sh --dest ~/.cursor/skills --dest /path/to/project/.agents/skills

# 仅卸载指向本仓库的软链，不影响其他技能（同样支持配合 --dest 使用）
./scripts/link-skills.sh --unlink
./scripts/link-skills.sh --dest ~/.cursor/skills --unlink
```

因为是软链，后续修改或拉取本仓库后，无需重新安装即可生效（新增或重命名技能后再跑一次 `./scripts/link-skills.sh` 即可）。

## 快捷提示词（可直接复制粘贴使用）

如果不方便触发 slash command，可以直接复制以下精简版提示词发给 Agent：

### 1. 测试完备性审计（对应 `/audit-tests`）

```text
对 git diff main...HEAD 做一次测试完备性审计（独立视角，先不改业务代码）：
1. 运行面匹配：改动是否在真实工件面验证过（而非只靠编译/单测自证）？未实跑的标 INCONCLUSIVE。
2. 测试真有效性：如果故意破坏本次核心行为，哪些现有测试仍会绿？是否有过度 mock、同义反复断言或耦合内部实现的测试？
3. 爆炸半径与安全前提：跳出 grep 调用方，找 1-2 个“本次改动之所以安全”的核心前提；按证据等级（L1口头 / L2代码行 / L3推演 / L4实跑代码 / L5运行态复现）标出证据，缺证据的直接用最小脚本或命令跑出结果，跑不了就标 UNPROVEN。
4. 盲区与补齐：列出常规单测测不到的高危路径（状态交错、边界、旧数据、性能 7 问等），按风险给出最便宜、能抓到真 bug 的补充测试建议（拒绝脆皮 mock 测试）。
```

### 2. 独立端到端验收（对应 `/accept`）

```text
请以独立用户视角对 git diff main...HEAD 做一次真实运行态验收（只验收，不改业务代码）：
1. 对照 Accepted Requirement 和 diff，列出关键验收路径（主路径、异常/边界态、真实副作用落盘、紧邻回归）。
2. 先确认运行的是本次最新构建/进程，再通过真实用户入口（UI / CLI / API）逐条实操，不走内部后门，也不把“单测绿/能编译”当验收通过。
3. 每条给出实测证据（真实命令与输出、回读结果或截图）。给结论前，每一项都必须有证据或已记录尝试。未开始的项标 INCONCLUSIVE 并写剩余动作，不标 BLOCKED；实际尝试被点名前提挡住才标 BLOCKED。若必须提前结束，只返回部分矩阵和剩余清单，不给最终结论。
4. 清理你自己启动的临时进程后，给出明确裁决：PASS / PASS+NOTES / FAIL / BLOCKED，列出发现的问题（附复现步骤）、未覆盖范围，以及一段可直接贴进 PR 的 Evidence 摘要。
```

### 3. 收尾简报与风险盯防（对应 `/wrap-up`）

```text
请用只读视角给我一份收尾简报（不要再改代码或起新任务）：
1. 先用一句话说明当前有哪些事在等我拍板（没有就直说没有）。
2. 用 100 字以内的大白话总结本次改了什么、结果如何（去掉 commit hash、构建日志和冗余路径，有截图/图表先放图），顺带点明途中顺手修掉的 bug 和还能你自己做完的收尾项。
3. 列出所有真正需要我决策的事项：每项写清我要选什么、你的推荐、对用户的影响、支撑证据和风险（低风险也要写），让我只看这一条就能拍板。
4. 最后加一段 Attention：跳出实现者视角反查本次对话和实际执行，列出 2-4 个最值得我盯防的风险点（证据薄弱的决策、跳过或只走替代面的验证、治标不治本的改动或容易看漏的隐患）。
```

### 4. 改前老代码与历史考古（对应 `/how-why`）

```text
先别改代码，只读分析目标模块/文件：
1. How（现状机制）：像给新接手的资深工程师做 onboarding 一样，讲清入口、运行时控制流/数据流、核心类型与状态归属、边界约定与非显而易见的坑，每处引用真实 file:line。
2. Why（历史动机）：结合 git log / git blame / commit 说明 / ADR，查清当年为什么这样设计、踩过什么坑；严格区分“记录里的事实”、“你的推断”和“记录没写明的部分”，并判断原来的原因今天是否还成立。
3. 最后给出动手修改前必须注意的 3 条关键约束。
```

### 5. 提交前去噪与清注释（对应 `/deslop`）

```text
对 git diff main...HEAD（含当前工作区改动）做一次提交前去噪：
1. 代码去噪：删掉不可能触发的防御分支、多余的兼容兜底、无用包装层、推测性抽象和顺手乱改的无关代码。
2. 注释与抑制清理：只保留 License、公开 API 文档注释、受限于外部依赖/平台的真实说明、带 issue/RFC 链接的约束、纯格式忽略；其余叙事注释、分隔横幅、注释掉的死代码全部删除。若注释是在解释自己代码的怪写法，直接做最小重构消掉注释；若发现 @ts-ignore / eslint-disable 掩盖了正确性或安全问题，清理并修根因；若遇到“请勿删除”类约束注释，先查 git 历史并提出用类型/测试/lint 固化的建议。
3. 文档去 AI 腔：去掉套话、空洞修饰、过度加粗、表情符号和抽象黑话，用具体机制和事实替代。
完成后重跑类型检查、lint 和受影响测试，报告删了什么、改了什么以及验证结果。
```

### 6. 门禁失败回环修复与证据失效重验（对应 `/remediate`）

```text
请对这些门禁/评审发现做根因修复（严禁放宽断言或降低验收标准；同一前提最多修 2 轮）：
1. 逐项定性分流：产品缺陷、测试缺失/虚绿、需求歧义、本地环境阻塞，或误报/低价值建议（附 file:line 或实跑证据明确拒绝）。
2. 对确认问题做最小根因修复并局部跑通校验。
3. 按改动文件类型计算失效门禁矩阵（Clean / Review / Audit / Accept），明确告诉我下一轮应该从哪一关重新验证。
```
