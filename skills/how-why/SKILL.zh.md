> 本文档为 [SKILL.md](./SKILL.md) 的中文翻译版，供人类阅读参考；Agent 实际加载英文原版 SKILL.md。

---
name: how-why
description: "只读梳理存量代码的当前运行机制（How）与 Git/PR 历史设计动机（Why）。"
disable-model-invocation: true
---

# 老代码与历史考古（How & Why）

在动手改动任何代码之前，先建立准确的现状心智模型，并摸清它当年为什么写成这样。

## 执行规则

1. **严格只读**：只浏览源码与仓库历史，不修改任何文件。
2. **范围不明先声明**：如果用户指代的目标略有歧义，先说明你的理解并直接开始排查，方便用户随时纠偏。
3. **保护主窗口上下文**：拉起一个**全新上下文窗口（fresh context window）**的只读 subagent 去执行代码遍历与历史挖掘，避免大量读取过程挤占主对话窗口。
4. **严格区分事实与推断**：每处结论必须引用真实 `file:line`、commit SHA、PR 编号或 ADR；推断部分必须明确标出，记录里没写明的地方如实说明“无记录”。

## 工作模式

默认同时执行 **How** 与 **Why**；如果用户明确只问运行机制或只问历史原因，则只深入对应部分。

### How（从源码梳清当前机制）

按“资深工程师带新接手同事做 onboarding”的标准讲清楚：

- 入口位置与主要调用方。
- 运行时控制流与数据流（必要时附简短调用树或时序草图）。
- 核心类型定义、状态归属方与模块/包边界。
- 关键不变量、隐式契约、非显而易见的坑以及分层归属约束。
- 所有机制说明均附带真实 `file:line` 引用。

### Why（从记录挖掘历史动机）

从历史记录中寻找答案，而不是仅靠当前代码反猜：

- 追查 `git log -S`、`git log -L`、`git blame`、commit 说明、ADR、`GLOSSARY.md`，以及相关 PR 讨论（如本地可用 `gh` 且有必要）。
- 定位最初引入该逻辑的提交，以及后续调整阈值、打补丁或修回归的关键提交。
- 将结论拆成三部分输出：
  - **记录中的事实**：原作者或讨论明确写下的原因，附 commit/PR 引用。
  - **推断**：历史未明写、结合上下文做出的假设（明确标为推断）。
  - **未知项**：现有历史记录无法回答的问题。
- 明确判断：当年做这个决定的前提条件，在今天的代码现状下是否依然成立。

## 输出格式

1. **核心心智模型**：3 到 5 句话概括该模块的本质。
2. **How（现状机制）**：运行流程、状态归属与关键边界（附 `file:line`）。
3. **Why（历史动机）**：起源与演进、记录事实 vs 推断 vs 未知项，以及原前提如今是否还成立。
4. **动手前必须注意的约束**：列出改前必须守住的 3 条关键约束、不变量或回归陷阱。
5. **下一步建议（Recommended Next Step）**：按交接契约点明精确的下一跳 slash command（`/grill-with-docs`、`/diagnosing-bugs`、`/hstack-mode` 或 `/implement`），并提供一行已带上上述 Top 3 `Watch-outs Before Editing` 约束的粘贴即用提示词。

## 交接契约

- **消费输入（Consumes）**：目标模块/文件（可选接收 `/sharpen` 的 `Rewritten Prompt` 或 `/reframe` 的 `Rewritten Description`）。
- **产出结果（Produces）**：`Mental Model Summary`、`How`、`Why` 与 `Watch-outs Before Editing`（Top 3 关键约束）。
- **下一步（Next）**：将 `Watch-outs Before Editing` 作为强制约束带入需求对齐（`/grill-with-docs` 或 Plan Gate）、开发实现、`/deslop`、`/code-review` 与 `/remediate`。
