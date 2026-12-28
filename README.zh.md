# hstack

> English: [README.md](./README.md)

个人 Agent Skills 工具集，为了配合 [`mattpocock/skills`](https://github.com/mattpocock/skills) 使用，并借鉴 [`pstack`](https://github.com/cursor/plugins/tree/main/pstack) 重写而成，补齐从“理解老代码”到“实证验收、门禁回环与交付简报”的后半程拼图。

**完全自包含**：所有检查清单、证据阶梯、专项配方与验收流程均已重写并内联在各技能中，不依赖安装 `pstack`。

## 两种总入口模式

| 命令 | 风格 | 适用场景 | 示例 |
| :--- | :--- | :--- | :--- |
| `/hstack-help` | 手动分步路由器 | 你想掌控节奏，在 7 套配方、正向步骤与失败回环之间问“下一步跑哪个” | `/hstack-help 我刚改完代码，接下来跑哪个？` |
| `/hstack-mode` | 配方编排器（人工把关 / `auto` / `auto-pr`） | 一条命令匹配配方，默认在 Plan Gate 停下等你确认；加 `auto` 自主跑完可逆步骤；加 `auto-pr`（Feature / Bug 通用）自动跑到门禁全绿并标 PR Ready（绝不自动 merge） | `/hstack-mode 给导出接口加 --json`、`/hstack-mode auto-pr <spec>` 或 `/hstack-mode auto-pr fix #214` |

## 完整开发闭环（`mattpocock/skills` + `hstack`）

```text
  ┌───────────────────────────── 长期进化反哺环 ─────────────────────────────┐
  ▼                                                                          │
[1. 理解现状]   /how-why (hstack) -> 产出 Watch-outs Before Editing          │
  │                                                                          │
  ▼                                                                          │
[2. 需求对齐]   /grill-with-docs (matt 或兜底) (+ /wayfinder /prototype)     │
  │             [/hstack-mode 在此停于 Plan Gate 等待确认]                   │
  ▼                                                                          │
[3. 实现与初审] /to-spec -> /to-tickets -> /implement 或 /implement-spec     │
  │             (已内置 /tdd + 初次 /code-review；草稿 PR 先别标 ready)      │
  │             (疑难 Bug 走 /diagnosing-bugs 或手动 /tdd，无内置初审)       │
  │                                                                          │
  │   ┌─────── 门禁 / CI / 风险回环边 (/remediate，同类上限 2 轮) ────────┐  │
  ▼   ▼        局部修复走增量 CR (<pre-remediate-sha>)，主观异味直接拒    │  │
[4. 去噪清理]   /deslop (hstack，CR 收敛后、审计前跑一次) ────────────────┤  │
  │             (未初审 diff -> /code-review <base>；结构/抑制修复 ->     │  │
  │              补增量 /code-review <pre-deslop-sha>；其余直进审计)      │  │
  ▼                                                                       │  │
[5. 测试审计]   /audit-tests (hstack) ────────────────────────────────────┤  │
  │               └── Follow-Up Leverage ──┐                              │  │
  ▼                                        ▼                              │  │
[6. 端到端验收] /accept (hstack) <── /setup-verify (hstack，漂移维护环) ──┤  │
  │               └── PR Evidence Block                                   │  │
  ▼                                                                       │  │
[7. PR 交付]    /pr (matt 或 PR Evidence Block 兜底) ─────────────────────┤  │
  │                                                                       │  │
  ▼                                                                       │  │
[8. 收尾简报]   /wrap-up (hstack) -> <100字总结 + 待拍板 + Attention ─────┘  │
  │                                                                          │
  ▼                                                                          │
[9. 复盘进化]   /retro (matt) ───────────────────────────────────────────────┘
                把 Attention 风险、Uncovered Scope 与 Follow-Up Leverage
                沉淀进 skills、Lint、类型检查、行为测试与 verify-<app>
```

**Accepted Requirement（已确认需求）**：用户澄清改变了行为或非目标时，写进关联 issue 或仓库规格。`/code-review` 和 `/accept` 使用该记录作为需求来源，不用聊天摘要或转述 prompt。

**7 套具名配方**：`Tiny Change`、`Investigation`、`Bug Fix`、`Feature`、`Refactoring`、`Performance`、`Docs / Verify Setup`。`/hstack-mode` 会直接按磁盘路径组合兄弟技能，在未安装 `mattpocock/skills` 时自动启用内置兜底路径，并按需从 [`skills/hstack-mode/recipes/`](skills/hstack-mode/recipes/) 加载专项纪律指南，不占常驻上下文。

> **两条实现路径、一套收敛顺序**：当阶段 3 走 `/implement` 或 `/implement-spec`（末尾已内置初次 `/code-review`）时，先用 `/remediate` + 增量 `/code-review <pre-remediate-sha>`（上限 2 轮）把硬缺陷收敛，再在 `/audit-tests` 前集中跑一次 `/deslop`（仅清注释/文案/死代码时直达 `/audit-tests`，不重复全量审查）。若阶段 3 走手动 `/tdd`、`/diagnosing-bugs` 或 `/hstack-mode`，则按 `/deslop` -> `/code-review <base>` -> `/audit-tests` 推进。

## 技能清单

每个技能目录均包含英文原版 `SKILL.md`（供 Agent 实际加载）与中文翻译版 `SKILL.zh.md`（供人类对照阅读），且全部设为 User-invoked（仅由你手动输入 `/技能名` 触发，零常驻上下文开销，也不会干扰 `mattpocock/skills` 的自动触发）。

| 技能 | 所在环节 | 一句话说明 | 英文原版 | 中文版 |
| :--- | :--- | :--- | :--- | :--- |
| `/how-why` | 动手前 | 只读梳理代码运行机制（How）与 Git/PR 历史动机（Why） | [SKILL.md](skills/how-why/SKILL.md) | [SKILL.zh.md](skills/how-why/SKILL.zh.md) |
| `/deslop` | 实现后 / 审计前 | 清理 AI 冗余代码、叙事废话注释、危险类型抑制与文档 AI 腔 | [SKILL.md](skills/deslop/SKILL.md) | [SKILL.zh.md](skills/deslop/SKILL.zh.md) |
| `/audit-tests` | 清理 / 审查后 | 审计运行面匹配度、测试防错能力、爆炸半径证据阶梯与性能基准 | [SKILL.md](skills/audit-tests/SKILL.md) | [SKILL.zh.md](skills/audit-tests/SKILL.zh.md) |
| `/accept` | 发 PR 前 | 独立用户视角端到端实测验收，输出裁决与可直接贴进 PR 的证据 | [SKILL.md](skills/accept/SKILL.md) | [SKILL.zh.md](skills/accept/SKILL.zh.md) |
| `/remediate` | 门禁回环 | 对门禁/CI/PR 评审发现按根因修复，并计算失效门禁与重验起点 | [SKILL.md](skills/remediate/SKILL.md) | [SKILL.zh.md](skills/remediate/SKILL.zh.md) |
| `/setup-verify` | 项目初始化 / 维护 | 为当前仓库创建或按受影响范围维护本地 `verify-<app>` 验收指南与功能地图 | [SKILL.md](skills/setup-verify/SKILL.md) | [SKILL.zh.md](skills/setup-verify/SKILL.zh.md) |
| `/wrap-up` | 任务收尾 | 大白话结果简报、待你拍板的决策清单，以及过程风险 Attention 审计 | [SKILL.md](skills/wrap-up/SKILL.md) | [SKILL.zh.md](skills/wrap-up/SKILL.zh.md) |
| `/hstack-help` | 闭环总控 | 映射全阶段、回环边、7 套配方与独立兜底的闭环路由器 | [SKILL.md](skills/hstack-help/SKILL.md) | [SKILL.zh.md](skills/hstack-help/SKILL.zh.md) |
| `/hstack-mode` | 总控编排 | 配方编排器（默认 Plan Gate，支持 `auto` / `auto-pr` 到 PR Ready、门禁回环与续跑状态） | [SKILL.md](skills/hstack-mode/SKILL.md) | [SKILL.zh.md](skills/hstack-mode/SKILL.zh.md) |

## 日常使用指南（`/hstack-mode`）

三档执行开关：**默认模式**（动手前停在 Plan Gate 等你确认）、**`auto`**（本地全自动跑完，推送/开 PR 前停）、**`auto-pr`**（全自动跑完所有门禁直到 **PR Ready**，永不自动 Merge）。在 `auto-pr` 下，遇到同类缺陷 `2/2` 未解决、Bug 无法在真实运行面改前复现或 `main` 基线已坏、规格存在歧义、缺少外部凭据或权限，或 `/wrap-up` 报出高危 `Attention` 风险时，会保持草稿 PR 并输出 `Resume State` 干净停下。

1. **做新功能（先对齐，再放手跑到 PR Ready）**
   - 先运行 `/grill-with-docs`，顺手用 `/to-spec`（大需求加 `/to-tickets`）把规格落盘，上下文较长时直接 `/clear`。
   - 交给 `/hstack-mode` 接管（自动跳过 `Align` 与 Plan Gate，加载 [feature.md](skills/hstack-mode/recipes/feature.md)，走完门禁并标 PR Ready）：
     ```text
     /hstack-mode auto-pr 按 docs/spec-json-export.md 实现，保持默认文本输出字节一致
     ```
2. **修 Bug（不用先 grill，直接丢给 `auto-pr`）**
   - 自动加载 [bug-fix.md](skills/hstack-mode/recipes/bug-fix.md)，强制先在真实运行面拿到改前必红复现（复现不出来直接 `BLOCKED` 停下，不盲猜打补丁）：
     ```text
     /hstack-mode auto-pr 修复 #214：网络超时重试时会重复写入订单记录
     ```
3. **重构或核心高敏模块（默认模式：先看方案再动手）**
   - 默认模式加载 [refactoring.md](skills/hstack-mode/recipes/refactoring.md)，先锁定可观测行为并在 **Plan Gate** 暂停，等你确认后再改代码：
     ```text
     /hstack-mode 重构 src/billing/ 拆分计费状态机，保持现有 API 行为完全不变
     ```
4. **性能优化或仅本地全自动跑完（`auto`）**
   - 自动加载 [performance.md](skills/hstack-mode/recipes/performance.md)，冻结灵敏度校验过的 benchmark、跑通 `audit-tests` 性能 7 问与 `accept` 实测，在推分支开 PR 前停下：
     ```text
     /hstack-mode auto: 把列表查询接口 P95 压到 200ms 以内，真实数据集下无错误
     ```
5. **特殊专项（按需加载）**
   - 只读取证（[forensics.md](skills/hstack-mode/recipes/forensics.md)）：`/hstack-mode 分析这份 profile.cpuprofile 为什么主线程卡死`
   - 高危对抗审查（[interrogate.md](skills/hstack-mode/recipes/interrogate.md)）：默认不开；触发时默认只派 1 个定向对抗者聚焦最危险的 1–2 个边界（仅在核心鉴权、资金或状态机大改动时扩到 2 个异模型并行）。示例：`/hstack-mode auto-pr <spec>，审查阶段加跑 interrogate，重点攻越权访问和并发双扣`
   - UI 像素级迁移（[visual-parity.md](skills/hstack-mode/recipes/visual-parity.md)）：`/hstack-mode auto-pr 把 Button 迁到新组件库，要求 visual parity 像素 diff 为 0`
   - 无现成配方的跨模块大工程（[custom-workflow.md](skills/hstack-mode/recipes/custom-workflow.md)）：`/hstack-mode 分阶段迁移旧鉴权与会话存储，先搭基线验证再逐片落地`

**四个省心习惯**：
- 每个新仓库先跑一次 `/setup-verify`，生成实跑验证过的 `verify-<app>` 指南，让后续 `/accept` 和 `auto-pr` 直接复用而不用每次现猜启动命令。
- 描述可核验的验收标准（真实行为或命令输出），不要手写步骤序列。
- 遇到暂停或阻塞后，直接开新窗口粘贴 `Resume State` 即可无损续跑。
- 想自己一步步点名执行（`/grill-with-docs -> /implement(-spec) -> /deslop -> /audit-tests -> /accept -> /pr`）时，随时用 `/hstack-help` 查询下一跳。

## 安装与更新

> **可选搭档**：推荐配合 [`mattpocock/skills`](https://github.com/mattpocock/skills)（`npx skills@latest add mattpocock/skills`）跑完整闭环；如果不安装，`/hstack-mode` 与 `/hstack-help` 也会自动走内置兜底流程。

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

# 创建软链到默认目录（如需覆盖同名目录加 --force）
./scripts/link-skills.sh

# 指定自定义目标目录（支持重复传入 --dest）
./scripts/link-skills.sh --dest ~/.cursor/skills --dest /path/to/project/.agents/skills

# 仅卸载指向本仓库的软链（也支持配合 --dest 使用）
./scripts/link-skills.sh --unlink
```

因为是软链，后续修改或拉取本仓库后，无需重新安装即可生效（新增或重命名技能后再跑一次 `./scripts/link-skills.sh` 即可）。

## 致谢与上游版本基线

本仓库的初衷是配合 Matt Pocock 的 [`mattpocock/skills`](https://github.com/mattpocock/skills) 跑通完整工程闭环，并将 [`pstack`](https://github.com/cursor/plugins/tree/main/pstack) 中优秀的工程原则、验证清单、专项配方与编排思想借鉴并重写为自包含的独立技能。

诚挚致谢：
- **Matt Pocock** 开源的 [`mattpocock/skills`](https://github.com/mattpocock/skills)（配套主干工作流技能库，`hstack` 负责补齐其后半程缺口且不复用其技能名）。
- **Lauren Tan (`poteto`) 与 Cursor 团队**开源的 [`pstack`](https://github.com/cursor/plugins/tree/main/pstack)（位于 [`cursor/plugins`](https://github.com/cursor/plugins)，`hstack` 的审计、实证验收、去噪、取证、对抗审查与总控编排纪律均受其启发并重写）。

### 当前借鉴的上游仓库与版本基线

基线已同步记录在 [`upstream.json`](upstream.json)（同步日期 `2026-12-17`），方便后续增量跟进：

| 上游项目 | 仓库地址 | 版本号 | 基线 Commit | Commit 日期 | 关系 |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `mattpocock/skills` | https://github.com/mattpocock/skills | `1.3.2` (`v1.3.2-40-g72188b2`) | [`72188b2`](https://github.com/mattpocock/skills/commit/72188b29f453b07d5759c56e303e1542cb1cea92) | `2026-12-04` | 配套主干技能库 |
| `pstack` (`cursor/plugins`) | https://github.com/cursor/plugins/tree/main/pstack | `0.15.51` | [`a0ddd1a`](https://github.com/cursor/plugins/commit/a0ddd1a6e4d568ff68fd6a7c3612192808f19c8e) (`pstack/`: [`aa9d1df`](https://github.com/cursor/plugins/commit/aa9d1dfec8a1e0a24e6cd71fb4f85d8ce66e75cb)) | `2026-12-04` (`pstack/`: `2026-12-03`) | 借鉴来源（技能、配方与工程原则） |

下次继续对比上游变更时，直接运行 `./scripts/diff-upstream.sh --fetch` 即可查看自上述基线以来的增量差异。
