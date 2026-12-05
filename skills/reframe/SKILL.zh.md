> 本文档为 [SKILL.md](./SKILL.md) 的中文翻译版，供人类阅读参考；Agent 实际加载英文原版 SKILL.md。

---
name: reframe
description: "提炼问题的专家术语与相邻领域类比，并重写需求描述。"
disable-model-invocation: true
---

# 专家术语重构（Reframe）

结合用户实际的文件、代码与描述（而不是泛泛总结），帮用户掌握正在做的事情在专业领域里的准确术语。

## 先消歧

如果用户的描述可能指向不止一个不同的问题：

1. 先列出 2 到 3 个候选问题，每个写明对应的唯一核心术语，以及用来区分彼此的可观测特征。
2. 选定最可能的一个继续展开，并说明选择理由。

## 四步重构

1. **8 到 12 个专家术语**（按对最终架构或实现的改变程度从高到低排序）。每个术语给出：
   - 术语名称及一句话大白话释义。
   - 它对应用户原描述或代码中的哪一部分。
   - 一个真正这样使用该术语的公开项目、论文或系统（如果附带链接，必须先核验确认用法一致；无法核验的引用和链接直接删掉）。
   - 掌握这个词后，用户可以怎样更精准地向 Agent 提要求。
2. **2 到 3 个相邻领域**：在别的名字下解决过同构问题的领域。每个领域说明：
   - 哪些经验可以直接迁移过来。
   - 这个类比到哪里会失效。
   - 有哪些好用的术语值得借回当前问题。
3. **被遗漏的关键点**：点出用户没提、但这个问题下必须关心的核心边界、不变量或常见陷阱。
4. **重写后的描述**：用这组精准术语重写一遍用户的原始需求描述。
5. **下一步建议（Recommended Next Step）**：点明精确的下一跳 slash command（`/grill-with-docs`、`/how-why` 或 `/hstack-mode`），并提供一行融入 `Rewritten Description` 与 `Missing Concerns` 的粘贴即用提示词。

每条内容都要具体实在，不凑废话；严禁编造引用或 URL。

## 交接契约

- **消费输入（Consumes）**：模糊的问题描述及相关仓库文件。
- **产出结果（Produces）**：`Expert Terms`、`Neighboring Fields`、`Missing Concerns` 与 `Rewritten Description`。
- **下一步（Next）**：将 `Rewritten Description` 与 `Missing Concerns` 传入 `/grill-with-docs`、`/how-why` 或 `/hstack-mode`。
