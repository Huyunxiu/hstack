> 本文档为 [SKILL.md](./SKILL.md) 的中文翻译版，供人类阅读参考；Agent 实际加载英文原版 SKILL.md。

---
name: setup-verify
description: "在当前仓库生成或维护端到端实跑验证过的本地验收指南与功能地图。"
disable-model-invocation: true
---

# 生成并维护项目验收指南（Setup Verify）

为当前仓库生成或巡检本地运行态验收指南（`verify-<app>`），让后续每次 `/accept` 都能按同一套可重复方式直接驱动真实应用并留存证据。

## 模式识别

先检查仓库中是否已存在验收指南（`.agents/skills/verify-*/SKILL.md`、`.claude/skills/verify-*/SKILL.md`、`.cursor/skills/verify-*/SKILL.md` 或 `docs/verify-*.md`）：

- 若不存在，进入 **Create Mode（创建模式）**。
- 若已存在，进入 **Maintain Mode（维护模式）**（除非用户明确要求为另一个端新建指南）。

## Create Mode（创建模式）

### 1. 先访谈仓库，不要先问人

先从代码库中自行回答以下五点，只有代码里确实看不出来的才问用户：

- **交互面（Surface）**：用户实际接触什么端（Web UI、CLI/TUI、桌面应用、API、基础库）？确定主交互面并列出其余端。
- **启动方式（Run）**：从 `package.json`、`Makefile`、`README` 或启动脚本提取精确的构建与启动命令，包括端口、环境变量、鉴权方式与初始化种子数据。
- **驱动方式（Drive）**：优先复用现有自动化框架（Playwright、Cypress、expect/PTY、curl/HTTP）；没有现成框架时选用该端最简单可重复的驱动手段。
- **观测证据（Observe）**：能采集什么证据（截图、终端录屏/文本记录、HTTP 响应体、退出码、数据库或文件回读）。
- **并发隔离（Isolate）**：两个实例能否通过独立端口与数据目录同时运行？若不能，明确写明必须串行驱动共享实例。

如果仓库当前连编译或启动都失败，先修好或精准报错，再生成指南。

### 2. 编写项目验收指南

生成 `.agents/skills/verify-<app>/SKILL.md`，包含 YAML frontmatter（`name: verify-<app>`、简短 `description`、`disable-model-invocation: true`）以及以下不允许留占位符的章节：

- **Launch**：从空/干净数据目录启动，包含数据库迁移与种子数据初始化，直到系统真正可用（不只是端口刚监听）。写明就绪判定信号。
- **Doctor**：一条只读健康检查命令，回答“当前实例是否值得测试”（进程存活、确实是最新构建/版本、端口与数据目录归属正确、鉴权有效）。
- **Drive**：基于真实项目的命令或稳定选择器（ARIA 标签、data 属性、子命令、路由），禁止使用脆皮屏幕坐标。
- **Evidence**：证据存放路径与判定标准（走真实用户路径、同时记录操作+结果状态+持久化副作用、实测验证 `--dry-run` 确实未产生副作用）。每条证据都必须能反向成立：说出行为消失时会改变的那个观察。把行为去掉后仍然通过的证据是漂移，不是证据。
- **Cleanup**：只停止本次运行启动的进程与临时数据，禁止按进程名批量 kill，且清理时绝不删掉已留存的证据文件。
- **Helpers**：如附带辅助脚本放在 `scripts/` 下，必须赋予可执行权限并在正文写明精确调用方式。

### 3. 初始化 Feature Map（功能地图）

创建 `.agents/skills/verify-<app>/features/README.md`，并为最核心的 3 到 5 个用户功能分别建档。每个功能文件固定包含四个小节：`Sub-features`、`How to get to it (user POV)`、`Driving it with <harness>`、`Gotchas`。

### 4. 交付前必须端到端实跑一遍

亲自按你刚写出的指南完整跑通一次：

1. 执行 Launch 启动应用。
2. 执行 Doctor 检查通过。
3. 真实驱动至少 1 个功能地图里的功能。
4. 捕获并留存证据。
5. 执行 Cleanup 清理现场，并核对证据文件在清理后依然完整存在于磁盘上。

遇到失败就修指南，并在每次失败重试后都执行 Cleanup，避免残留僵尸进程或占用端口。从未实际跑通过的指南只是草稿，不能交付。

## Maintain Mode（维护模式）

1. **严禁修改业务代码**：只允许修改验收指南所在目录（`SKILL.md`、`features/` 及其自有 helper）。如果实测发现应用功能真的坏了，直接回报为产品回归缺陷，绝不靠改文档去掩盖问题。
2. **源码核对功能地图**：检查索引是否有遗漏或死链。若功能较多，可并发拉起多个**全新上下文窗口（fresh context window）**的只读 subagent（每个功能一个）对照源码核对入口并标出文档漂移。
3. **执行一轮完整实测**：Launch、开测前与失败后均跑 Doctor、逐一实跑已登记功能、留存证据并清理现场（保留证据）。记录 PASS 之前，先确认驱动确实走到了被测事件：在动作发生之前就写下的 PASS 什么也证明不了。确实因前提缺失无法触达的功能标为 `BLOCKED`，写明缺失的前置条件与尝试过的路径。
4. **输出结论**：`clean`（全覆盖且无漂移）、`changed`（已修正指南或脚本并实跑复验通过）或 `blocked`（写明阻塞原因或发现的产品回归）。

## 下一步建议（Recommended Next Step）

末尾固定输出**下一步建议**：在 Create Mode 成功或 Maintain Mode 返回 `clean` / `changed` 时推荐 `/accept`，在 Maintain Mode 因产品回归返回 `blocked` 时推荐 `/remediate`，并附上一行引用具体指南路径或回归问题的粘贴即用提示词。

## 交接契约

- **消费输入（Consumes）**：目标仓库源码、现有 `verify-*` 指南（Maintain Mode），以及 `/accept` 或 `/audit-tests` 标出的指南漂移或 `Follow-Up Leverage`。
- **产出结果（Produces）**：经过端到端实跑证明的 `.agents/skills/verify-<app>/SKILL.md`、`features/` 功能地图与结论（`clean` / `changed` / `blocked`）。
- **下一步（Next）**：
  - `clean` 或 `changed` -> `/accept` 按新指南验收当前分支改动。
  - `blocked`（产品回归）-> `/remediate` 修复产品缺陷后再重跑 `/setup-verify` 或 `/accept`。
