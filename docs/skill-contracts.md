# 技能契约

技能是能力，不是阶段。每个技能只声明自己需要什么、产出什么；顺序只存在于配方（`skills/dev-loop/recipes/`）。

机器可读版本是 `skills/dev-loop/contracts.json`，随技能一起安装；本文档的表格由它生成。

这张表覆盖 hstack 与 `mattpocock/skills` 的工作技能。matt 的技能不能改，所以跨库的组合契约只能记在这里，不能写进它们的 `SKILL.md`。

## 五条规则

1. **技能只给裁决，拦截属于配方。** `/audit-tests` 报出 Must Fix，不等于它有权阻止任何事；是否拦在合并前，由配方或 `/pr` 的前置条件决定。
2. **组合的接口是工件，不是对话上下文。** 每个产物带 `{base, head, fingerprint}`。这样跨会话、跨人都能接上，A 也不需要知道下游是谁。
3. **缺前提要明说。** 没有 spec 时，`/audit-tests` 只能声称查过测试，不能声称查过需求。表格最后一列就是这条边界。
4. **编排器只内联自己文本覆盖的技能。** 表格的「编排器可代劳」列说明这一步能否由编排器完成。`handoff` 步骤必须由人跑，所以 `auto: true` 的配方不能包含它们。
5. **词汇层不是流水线步骤。** `codebase-design` 这类技能不产出工件，只在你需要精确词汇时查阅，不能写进配方；`check` 会拒绝 `vocabulary` 或 `orchestrator` 角色出现在步骤里。设计问题在 spec 定稿前用 `/prototype` 回答，接缝在 spec 里定，所以流程图里没有独立的「设计」状态。

## 契约表

<!-- contracts:begin -->
| 角色 | 技能 | 来源 | 需要 | 产出 | 编排器可代劳 | 缺前提时不能声称 |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| 入口 | `triage` | matt | `request` | `brief` | 否 | 没有 issue tracker 时只能手工维护角色 |
| 对齐 | `grill-with-docs` | matt | `request` | `brief` | 否 | 没有仓库可写 GLOSSARY.md 时退化为纯访谈 |
| 规格 | `to-spec` | matt | `brief` | `spec` | 否 | 需求仍模糊时先回 grill-with-docs |
| 规格 | `to-tickets` | matt | `spec` | `spec` | 否 | 单点改动不必拆票 |
| 设计 | `domain-modeling` | matt | `request` | `notes` | 否 | 产出术语与 ADR，不产出代码 |
| 设计 | `prototype` | matt | `request` | `notes` | 否 | 原型结论不等于可交付 spec |
| 设计 | `research` | matt | `request` | `brief` | 否 | 只给一手资料结论，不给实现 |
| 设计 | `wayfinder` | matt | `request` | `notes` | 否 | 只适合大而模糊的范围 |
| 构建 | `implement` | matt | `spec` 或 `brief` 或 `request` | `diff` | 是 | 没有完成标准时只能按字面实现 |
| 构建 | `implement-spec` | matt | `spec` | `diff` | 否 | 工单图不完整时并发会撞车 |
| 构建 | `tdd` | matt | `spec` 或 `brief` 或 `request` | `diff` | 是 | 没有接缝约定时测试会耦合实现 |
| 检查 | `accept` | hstack | `diff` | `acceptance-report` + `findings` | 是 | 没有可运行的构建时只能报 BLOCKED |
| 检查 | `audit-tests` | hstack | `diff` + 可选 `spec` | `audit-report` + `findings` | 是 | 没有 spec 时不能声称需求覆盖 |
| 检查 | `code-review` | matt | `diff` + 可选 `spec` | `review-report` + `findings` | 是 | 没有 spec 时 Spec 轴标 UNCOVERED；编排器内联版只覆盖两轴，不带完整 smell 基线 |
| 检查 | `how-why` | hstack | `repo` | `notes` | 是 | 只解释现状，不判断对错 |
| 修复 | `deslop` | hstack | `diff` | `diff` | 是 | 只去噪音，不改行为 |
| 修复 | `diagnosing-bugs` | matt | `request` 或 `diff` | `findings` | 是 | 只定位根因，不负责修复 |
| 修复 | `improve-codebase-architecture` | matt | `repo` | `findings` | 否 | 结构性建议，不替代具体改动 |
| 修复 | `remediate` | hstack | `findings` + 可选 `diff` | `diff` + `findings` | 是 | 没有 diff 指纹时不能声称下游裁决已作废 |
| 交付 | `pr` | matt | `diff` + 可选 `acceptance-report` | `pr-body` | 是 | 没有验收证据时只能写「未验证」 |
| 仓库设置 | `setup-verify` | hstack | `repo` | `verify-guide` | 否 | 只覆盖实际跑过的路径 |
| 收尾 | `reflect` | hstack | — | `lessons` | 否 | 写进 skill 前需要人工确认范围 |
| 收尾 | `retro` | matt | — | `lessons` | 否 | 只反思过程，不改代码 |
| 收尾 | `wrap-up` | hstack | — | `summary` | 是 | 没有会话上下文时只能总结已有工件 |
| 辅助 | `reframe` | hstack | `request` | `notes` | 否 | 只给术语与类比，不给方案 |
| 辅助 | `sharpen` | hstack | `request` | `request` | 否 | 只改写任务表述，不补充事实 |
| 辅助 | `technical-writing` | hstack | — | — | 否 | 只改表达，不验证内容 |
| 词汇 | `codebase-design` | matt | — | — | 否 | 只给词汇，不产出工件 |
| 编排 | `dev-loop` | hstack | `request` | — | 否 | 只路由，不执行 |
| 编排 | `hstack-auto-mode` | hstack | `request` | — | 否 | 没有可检查完成标准时先问一句 |
| 编排 | `hstack-mode` | hstack | `request` | — | 否 | 配方未定义时停在计划门 |
<!-- contracts:end -->

## 配方

配方是一串技能的排列，外加条件与退出条件。它不改技能，只决定这一次怎么串。

| 配方 | 做什么 | 自动 | 何时用 |
| :--- | :--- | :--- | :--- |
| [`full-loop`](../skills/dev-loop/recipes/full-loop.json) | 入口到可合并的 PR | 否 | 新功能或非平凡改动 |
| [`build-and-ship`](../skills/dev-loop/recipes/build-and-ship.json) | 从已有 spec 到 PR | 是 | spec 已定，想全自动交付 |
| [`hotfix`](../skills/dev-loop/recipes/hotfix.json) | 缺陷到最小修复的 PR | 是 | 线上问题、回归 |
| [`review-only`](../skills/dev-loop/recipes/review-only.json) | 只审一份 diff | 是 | 已有分支想体检 |
| [`audit-only`](../skills/dev-loop/recipes/audit-only.json) | 只查测试是否假绿 | 是 | 单测全绿但心里没底 |
| [`close-the-loop`](../skills/dev-loop/recipes/close-the-loop.json) | PR 之后的合并、冒烟、收尾与复盘 | 否 | PR 已开，准备合并 |

配方里可以用 `manual` 代替 `skill` 表示人工门（目前是 `merge` 和 `postmerge`），`auto: true` 的配方不允许出现。状态图顶部可以选一条配方，只高亮它经过的状态（`docs/loop-state.html#recipe=full-loop` 可深链）。

`auto` 为真的配方不含 `handoff` 步骤，`/hstack-auto-mode` 可以一路跑完；其余的需要 `/hstack-mode`，遇到人工步骤会停下来把命令交给你，而不是假装做完了。

```bash
# 在 hstack 仓库根目录执行
python3 scripts/check-contracts.py list     # 看每个配方的步骤
python3 scripts/check-contracts.py check    # 校验依赖和文档新鲜度
python3 scripts/check-contracts.py render   # 重新生成上面的表
```

新增配方：在 `skills/dev-loop/recipes/` 放一个 JSON，然后跑 `check`。校验会拦住两类错误：配方引用了不存在的技能，以及某一步需要的东西此前没有任何技能产出。

## 单独使用

任何技能都能直接跑：`/code-review main`、`/audit-tests`、`/accept`、`/deslop`。配方只是把产出串起来，不改变单跑的语义。单跑时缺了前置工件，技能按表中最后一列降级声明输出，而不是假装前置已经做过。

一个例子：只跑 `/audit-tests`，它会检查运行面、反事实有效性和爆炸半径，但不会声称需求覆盖，因为没有 spec 可比。
