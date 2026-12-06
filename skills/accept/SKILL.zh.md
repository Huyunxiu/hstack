> 本文档为 [SKILL.md](./SKILL.md) 的中文翻译版，供人类阅读参考；Agent 实际加载英文原版 SKILL.md。

---
name: accept
description: "以独立视角对真实运行态产物执行端到端验收测试。"
disable-model-invocation: true
---

# 独立端到端验收（Accept）

站在独立最终用户的视角操作改动后的真实系统，在交付或发 PR 前拿出可核验的实测证据。

## 不可妥协的规则

1. **独立验收者**：如果在编写代码的同一个会话中触发本技能，应拉起一个**全新上下文窗口（fresh context window）**的 subagent 来执行验收，避免开发时的假设污染判断。
2. **只验收，不改业务代码**：验收只负责发现并记录问题，严禁为了通过验收而修改业务逻辑、放宽验收标准或绕过缺失的前置条件。
3. **单测通过 / CI 绿 ≠ 验收通过**：必须通过真实用户入口（UI、CLI、HTTP/API 或公开库边界）驱动运行态系统，严禁调用内部 setter 或测试专用后门凑结果。
4. **宁可失败也不伪装通过**：无法触达或未实际跑通的项，如实标记为 `BLOCKED` 或 `INCONCLUSIVE`。
5. **探针必须能失败**：每条实机检查都要说出「行为不存在时会不同的那个观察」。若通过与失败看起来完全相同（例如在重试窗口内统计日志行数，无论修没修都是同样的数字），把该项在矩阵里标成 `INCONCLUSIVE`，并在 `未覆盖范围声明` 里点名。

## 执行步骤

### 1. 建立用户视角验收清单

- 读取本次需求来源（spec、issue 或对话约定）、项目术语表 `GLOSSARY.md`（如有），以及 `git diff <base>...HEAD`（默认 `main`）。
- 如果仓库中已有本地验收指南（如 `.agents/skills/verify-*/SKILL.md`、`.claude/skills/verify-*/SKILL.md`、`.cursor/skills/verify-*/SKILL.md` 或 `docs/verify-*.md`），优先严格遵循其中的 Launch、Doctor、Drive、Evidence 与 Cleanup 规范。
- 验收清单必须覆盖四类场景：
  1. **核心主路径**：用户如何触发功能、中间有哪些可见反馈、最终产出是什么。
  2. **异常与边界态**：非法输入、空态、错误提示、取消或重试、缺少前置条件时的表现。
  3. **持久化副作用**：不只是看表面返回或界面变化，还要把写入的文件、数据库记录、外部请求、退出码和日志读回来核对。
  4. **相邻回归与体验细节**：紧邻的既有功能是否仍正常，报错信息是否告诉用户接下来该怎么做。

### 2. 启动并做健康检查（Doctor）

- 使用项目真实的开发或生产启动命令构建并启动改动后的产物。
- 开测前先做一次只读 **Doctor** 检查：确认当前运行的进程、端口、二进制或构建产物确实来自当前分支的最新改动（避免连到旧进程或缓存构建），且初始数据、鉴权与依赖服务均已真正就绪。

### 3. 逐项实测并留存证据

- 在真实运行面上逐条执行验收清单中的每一项。
- 同时记录操作动作、结果状态与副作用证据：精确命令、关键原始输出、回读数值、响应体、日志或截图路径。
- 如果涉及 `--dry-run` 或测试模式，必须通过实际观察（文件、git refs、网络或日志）确认它真的跳过了副作用，不能只信参数名称。
- 若某条路径因缺少环境、凭证、权限或外部依赖无法触达，记录具体前置卡点与已尝试的路径，标为 `BLOCKED`。绝不降级验收路径来强行通过。

### 4. 清理现场并确认证据留存

- 只清理本次验收自己启动的进程、临时文件与测试脏数据，禁止按通用进程名批量误杀。
- 清理完成后，再次核对报告中引用的每一张截图、日志或输出文件仍在指定路径完整存在。

## 输出格式

1. **验收结论**（四选一）：
   - `PASS`：所有验收项均已实测通过且证据完整。
   - `PASS+NOTES`：核心功能实测通过，存在少量非阻塞的体验或运维注意事项。
   - `FAIL`：发现真实缺陷或未满足需求。
   - `BLOCKED`：因明确的环境或前置条件阻塞，核心路径未能完成真实运行态验收。
2. **验收结果明细表**：验收项 | 类别 | 状态（`PASS` / `FAIL` / `BLOCKED` / `INCONCLUSIVE`） | 实测动作与留存证据。
3. **发现的问题**（如有，按 `Blocker` 在前、`Minor` 在后排序）：预期行为、实际表现、最小复现步骤与原始报错/输出证据。
4. **未覆盖范围声明**：坦诚说明本次验收没有测到哪些部分及具体原因，并点明本地 `verify-<app>` 指南中发现的任何漂移或覆盖缺口。标成 `INCONCLUSIVE` 的项也写在这里：它跑过了，但通过与失败看起来一样，所以它不带证据。
5. **可直接贴进 PR 的 Evidence 摘要**：整理成简短的 Before / After（或关键实测输出）片段，方便直接放进 `/pr`。
6. **下一步建议（Recommended Next Step）**：根据 `Acceptance Verdict` 点明精确的下一跳 slash command（`PASS` / `PASS+NOTES` 走 `/pr` + `/wrap-up`；`FAIL` 或本地可解 `BLOCKED` 走 `/remediate`；`verify-<app>` 漂移走 `/setup-verify`；外部阻塞走 `/wrap-up`），并提供一行引用具体发现或 `PR Evidence Block` 的粘贴即用提示词。

## 交接契约

- **消费输入（Consumes）**：原始需求或规格、`git diff <base>...HEAD`、本地 `verify-<app>` 指南（如有），以及 `/audit-tests` 的 `Surface Coverage Table`。
- **产出结果（Produces）**：`Acceptance Verdict`（`PASS` / `PASS+NOTES` / `FAIL` / `BLOCKED`）、`Acceptance Matrix`、`Findings`、`Uncovered Scope`（含 `verify-<app>` 漂移）与 `PR Evidence Block`。
- **下一步（Next）**：
  - `PASS` 或 `PASS+NOTES` -> `/pr`（复用 `PR Evidence Block`）与 `/wrap-up`。
  - `FAIL` -> `/remediate`，按矩阵重跑失效门禁。
  - `BLOCKED` -> 本地前提缺失走 `/remediate`，外部权限/资源缺失交 `/wrap-up` 上报。
  - 发现 `verify-<app>` 过时或缺失 -> `/setup-verify`（Maintain 或 Create Mode），完成后重跑 `/accept`。
