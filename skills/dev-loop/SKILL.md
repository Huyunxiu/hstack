---
name: dev-loop
description: "Router mapping the full engineering closed loop combining mattpocock/skills and hstack."
disable-model-invocation: true
---

# Dev Loop

Route any engineering situation to the right next step across `mattpocock/skills` and `hstack`.

This is a **router**: inspect the user's current state, read the target skill's `SKILL.md` before recommending a step or shortcut, and tell the user which slash command to run next. Never invoke user-invoked skills directly via tool calls; present the command and a ready-to-send prompt so the human stays in control.

## Entry Points

- **`/dev-loop`**: step-by-step manual router (tells you what to run next; you trigger each step).
- **`/hstack-mode`**: human-gated orchestrator (matches a playbook, pauses at the Plan Gate for confirmation, then builds and verifies).
- **`/hstack-auto-mode`**: autonomous orchestrator (locks finish condition, runs the full loop end to end, pauses only on hard blockers or irreversible actions).

## The Full Closed Loop (`mattpocock/skills` + `hstack`)

This order is one recipe (`recipes/full-loop.json` in this skill's folder), not a requirement. Every skill below also runs on its own; the recipe only fixes an order and an exit condition. Contracts live in `docs/skill-contracts.md`.

1. **Understand Existing Code** -> `/how-why` (`hstack`): read-only code mechanics and git/PR history before touching unfamiliar or legacy subsystems.
2. **Align Intent & Domain Model** -> `/grill-with-docs` (`matt`), or `/wayfinder` for huge foggy efforts, `/prototype` to answer design questions with code, `/research` for primary-source reading.
3. **Specify & Build** -> `/to-spec` -> `/to-tickets` -> `/implement` or `/implement-spec` with `/tdd` (`matt`). For stubborn defects, use `/diagnosing-bugs` (`matt`).
4. **Clean Before Review** -> `/deslop` (`hstack`): strip AI bloat, narrating comments, unsafe suppressions, and prose slop from the diff.
5. **Static Code Review** -> `/code-review` (`matt`): two-axis Standards + Spec diff review.
6. **Audit Test Completeness** -> `/audit-tests` (`hstack`): check surface match, counterfactual test effectiveness, blast radius evidence ladder, and benchmark validity.
7. **Live End-to-End Acceptance** -> `/accept` (`hstack`), backed by `/setup-verify` (`hstack`) for repeatable project verification guides.
8. **Open PR** -> `/pr` (`matt`): reuse `/accept`'s verified Evidence block.
9. **Human Closing Briefing** -> `/wrap-up` (`hstack`): 1-minute plain summary, pending decisions, and independent Attention risk audit.
10. **Retro & Structural Lock-in** -> `/retro` (`matt`) + `/reflect` (`hstack`), plus periodic `/improve-codebase-architecture` (`matt`).

## Problem Loop-back

`/code-review`, `/audit-tests`, and `/accept` are read-only: they return findings and never fix them. When a finding requires code, run `/remediate` (`hstack`). It gives every finding a disposition, dispatches fixes to a fresh context, re-proves each fix against its own check, and voids every gate verdict made on the previous diff. Do not patch straight from a review report and then re-run only the gate that failed.

When you hand off to `/code-review`, pass the fixed point and the spec location, for example `Run /code-review main against docs/specs/export.md`. Without a spec the Spec axis falls back to `no spec available` and only Standards gets checked.

## Recipes

A recipe is one optional order over the skills; every skill still runs alone.

| Recipe | Use when |
| :--- | :--- |
| `full-loop` | New feature, from intake to PR |
| `build-and-ship` | Spec already exists; the only fully autonomous path to a PR |
| `hotfix` | Defect with a reproduction, no spec |
| `review-only` | Review a diff without touching code |
| `audit-only` | Check the tests without touching production code |
| `close-the-loop` | After the PR: merge, post-merge smoke, wrap-up, retro |

`/hstack-mode <recipe>` follows one with a plan gate; `/hstack-auto-mode <recipe>` runs the recipes marked `auto: true`. Recipe files live in `recipes/` next to this skill, and each one lists its steps and exit conditions.

## Quick Situation Router

| Situation | Recommended Next Command | Source |
| :--- | :--- | :--- |
| About to edit unfamiliar legacy code | `/how-why <target>` | `hstack` |
| Starting a new feature or clarifying fuzzy requirements | `/grill-with-docs` | `matt` |
| Hard or intermittent bug with unclear root cause | `/diagnosing-bugs` | `matt` |
| Finished implementing; diff feels noisy or comment-heavy | `/deslop` | `hstack` |
| Diff is clean; want Standards + Spec review | `/code-review <base>` | `matt` |
| Tests pass, want to verify they are not false greens or missing blast radius | `/audit-tests` | `hstack` |
| Review, audit, or acceptance returned findings that need code changes | `/remediate` | `hstack` |
| Want one fixed combination instead of picking step by step | `/hstack-mode <recipe>` | `hstack` |
| Need real running-app proof before merging or opening PR | `/accept` | `hstack` |
| Repeating manual app-launch/test steps across PRs | `/setup-verify` | `hstack` |
| Ready to write PR description with real evidence | `/pr` | `matt` |
| Work finished or paused; want plain summary + decisions + risk audit | `/wrap-up` | `hstack` |
| Session taught a lesson or same mistake happened twice | `/retro` or `/reflect` | `matt` / `hstack` |

## Standalone Thinking & Writing Helpers

- **`/sharpen`** (`hstack`): when a prompt feels shallow; deepens the task to expert standards before running it.
- **`/reframe`** (`hstack`): when an idea feels fuzzy; surfaces expert terminology and neighboring-field analogies before `/grill-with-docs`.
- **`/technical-writing`** (`hstack`): when drafting or reviewing READMEs, RFCs, technical docs, or PR bodies.

## Choosing Rigor (Skip Ceremony When Appropriate)

- **Tiny, isolated change** (typo, single obvious fix with clear local test): `/implement` -> `/code-review` -> `/accept` (or quick command check) -> `/pr`. Skip `/how-why`, `/to-spec`, and `/setup-verify`.
- **Standard feature or non-trivial bug in existing code**: `/how-why` (if unfamiliar) -> `/grill-with-docs` -> `/implement` -> `/deslop` -> `/code-review` -> `/audit-tests` -> `/accept` -> `/pr` -> `/wrap-up`.
- **Multi-session or high-risk change**: use `/to-spec` + `/to-tickets`, run `/setup-verify` once, enforce the full loop, and close with `/reflect` to lock lessons into repo guardrails.

## Output

State where the user currently sits in the loop, recommend the exact next slash command (plus one optional fallback if two paths make sense), and give a one-line prompt they can paste immediately.
