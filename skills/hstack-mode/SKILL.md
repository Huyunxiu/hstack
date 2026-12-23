---
name: hstack-mode
description: "Recipe orchestrator with Plan Gate by default, auto and auto-pr modes, verification gates, and remediation loops."
disable-model-invocation: true
---

# hstack Mode

End-to-end engineering orchestrator. Frame the goal, run the matching named recipe across `hstack` and `mattpocock/skills`, pause at Plan Gate by default (or run autonomously under `auto` / `auto-pr`), enforce verification gates with bounded remediation loops, and close with plain-language reporting plus evolution prompts.

## 1. Frame the Goal & Execution Mode

Restate in 2 to 4 plain sentences:

- The user's goal.
- The smallest sound change that satisfies it.
- The explicit, checkable finish condition (pass or fail on real behavior, never "it compiles").

**Execution Mode**:
- **Default (Human-Gated)**: pause at the Plan Gate before editing product code. For `Feature` and `Refactoring`, `Align` always runs `grill-with-docs`. A request that looks clear is not a completed `Align`. When `grill-with-docs` is available, do not replace the interview with direct questions.
- **Auto Override** (when the prompt includes `auto`, `"don't stop"`, `"run until done"`, `"be fully autonomous"`, or equivalent): lock the checkable finish condition immediately (ask one short clarifying question only if none is given and none can be safely inferred from the repo or spec; otherwise start without waiting), skip the routine Plan Gate across reversible steps, settle open technical forks with throwaway scratch experiments instead of asking the user, and maintain a compact **Decision Trail** (`Phase | Decision | Why | Evidence Pointer | Result`) for multi-step or long runs.
- **Auto-to-PR (`auto-pr`)** (when the prompt includes `auto-pr`): includes all Auto Override behavior and pre-authorizes creating/pushing a feature or fix branch, opening or updating a draft PR, and marking it **Ready for Review** (with `accept`'s `PR Evidence Block`) once every required gate passes and fresh-context `wrap-up` finds zero critical pre-merge `Attention` flags. Recipe-aware entry: if an aligned spec, issue, or `to-tickets` task graph is provided (e.g., after `/grill-with-docs` + `/to-spec`), skip `Align` and start at `Build`; for `Bug Fix`, never skip `Understand` (if unfamiliar) or failing-before reproduction on the real surface (`diagnosing-bugs`); for `Performance`, never skip baseline profiling and the 7-point benchmark check.

## 2. Select a Named Recipe

Pick one recipe and copy its stages into your working checklist at the start of the task, before any design work or file change (`**Plan Gate**` pauses in default mode and is bypassed under Auto Override and `auto-pr`):

| Recipe | When to Use | Stages |
| :--- | :--- | :--- |
| `Tiny Change` | Single-file fix or typo with clear local check | Build -> Clean (light) -> Review (quick) -> Targeted Live/Command Check -> Wrap Up |
| `Investigation` | Read-only diagnosis, architecture walkthrough, or history check | Understand (`how-why`) -> Wrap Up (edit zero product files) |
| `Bug Fix` | Defect or regression with unclear or clear cause | Understand (if unfamiliar) -> Repro & Root Cause (`diagnosing-bugs` fallback) -> **Plan Gate** -> Fix + Regression Test -> Clean -> Review -> Audit -> Accept -> Ship -> Wrap Up -> Evolve Check |
| `Feature` | New behavior or multi-module capability | Understand (`how-why`) -> Align (`grill-with-docs` fallback; `GLOSSARY.md`/ADR; prototype forks) -> **Plan Gate** -> Build (`tdd` vertical slices; `to-spec` + `to-tickets` if large) -> Clean -> Review -> Audit -> Accept -> Ship -> Wrap Up -> Evolve Check |
| `Refactoring` | Structural cleanup preserving external behavior | Understand -> Pin observable behavior -> Subtract dead weight -> **Plan Gate** -> Incremental units + parity checks -> Clean -> Review -> Audit -> Accept -> Ship -> Wrap Up -> Evolve Check |
| `Performance` | Speedup, latency, memory, or throughput claim | Understand -> Profile limiter + baseline -> **Plan Gate** -> Optimize -> Clean -> Review -> Audit (mandatory 7-point benchmark check) -> Accept (E2E measurement) -> Ship -> Wrap Up -> Evolve Check |
| `Docs / Verify Setup` | README/RFC/PR docs OR repeatable live verification guide | Docs: Understand (verify real paths) -> Draft concise doc -> Clean (prose) -> Verify links/commands -> Wrap Up. Harness: `setup-verify` (proven E2E) -> Wrap Up |

### Recipe Re-selection & Stage State

When a task first selects a recipe, say the recipe name and the reason in one plain sentence. On every reply that advances the task, show the active state: `Recipe: <name> | Stage: <stage> | Gate: <next gate> (pending|passed)`.

When the request changes from a question to a change, or from one kind of work to another, stop before designing. Re-select the recipe, announce `Recipe changed: <old recipe> -> <new recipe>` with the reason, and carry earlier findings as evidence only. Stages completed under the old recipe do not count under the new recipe.

### Specialized Recipe Guides (Load On Demand)

Read only the matching guide on disk (relative to this `SKILL.md`) when that branch triggers; leave all others unread to keep context lean:

| Branch | Guide to Read Before Acting |
| :--- | :--- |
| `Feature` (new behavior, boundary/type design, idempotent workflows, or bulk migration) | `recipes/feature.md` |
| `Bug Fix` (defect or regression) | `recipes/bug-fix.md` |
| `Refactoring` (behavior-preserving structural change) | `recipes/refactoring.md` |
| `Performance` (speedup, latency, memory, or iterative hillclimb) | `recipes/performance.md` |
| Live CPU/memory/CDP capture or existing trace/heap/spindump forensics (`Investigation`) | `recipes/forensics.md` |
| Pixel-exact UI migration (`Refactoring`) | `recipes/visual-parity.md` |
| High-risk diff or design needing adversarial proof-only review (auth, billing, concurrency, migrations) | `recipes/interrogate.md` |
| Large, cross-cutting, or composite task matching no named recipe | `recipes/custom-workflow.md` |

## 3. Skill Resolution & Standalone Fallbacks

Never call the `Skill` tool on user-invoked skills. Resolve each step's `SKILL.md` on disk in order (`../<name>/SKILL.md`, `.agents/skills/<name>/SKILL.md`, `~/.claude/skills/<name>/SKILL.md`, `~/.agents/skills/<name>/SKILL.md`) and follow its full checklist (omit leaf-skill `Recommended Next Step` human prompts when orchestrating).

`grill-with-docs` is a shim. Before asking the first question, resolve and read both `grilling/SKILL.md` and `domain-modeling/SKILL.md`. Run `grilling` in rounds: ask the whole frontier in one round, number every question, give a recommended answer, and wait for the user's answers. Do not proceed to Plan Gate until the frontier is empty and the user confirms shared understanding. Record settled terms in the context's `GLOSSARY.md`; offer an ADR only when the domain-modeling criteria hold.

Keep one **Accepted Requirement** for review and acceptance: the linked issue, repository spec, or requirement file. When a user clarification changes behavior or non-goals, write it into that record before the gate. Pass that same source pointer, not a condensed paraphrase, to both the review and accept subagents.

For independent read-only stages (`how-why`, `deslop` Phase 1, `code-review`, `audit-tests`, `accept`, and `wrap-up` Attention), dispatch a subagent with a **fresh context window** carrying the resolved `SKILL.md` path, diff/spec pointers, and `Watch-outs Before Editing` from `how-why`. Open every subagent kickoff with `Read <abs-path-to-hstack-mode>/worker.md before anything else.` so nested workers inherit the operator's guardrails.

During Build, drive `tdd` vertical slices directly rather than running `implement` or `implement-spec`'s bundled `code-review` and PR-ready tail. This preserves `Build -> Clean -> Review -> Audit -> Accept` without duplicate reviews or marking a draft PR ready before `Audit` and `Accept` pass. For a multi-ticket spec with a `to-tickets` task graph, you may run parallel fresh-context `tdd` implementer subagents in isolated worktrees merging into one integration branch, while holding back any PR-ready flip until `Clean -> Review -> Audit -> Accept` and `wrap-up` Attention all pass. If resuming after `implement` already ran, run `deslop` and apply its post-`implement` shortcut (jump to `Audit` if cleanup only removed comments, prose, or dead lines; run delta `code-review <pre-deslop-sha>` if structural or suppression fixes ran).

If a paired skill (such as `mattpocock/skills`) is not installed locally, use its inline fallback below:

| Missing Skill | Inline Fallback Behavior |
| :--- | :--- |
| `grill-with-docs` | Run the interview by rounds: ask the whole frontier, number every question, give a recommended answer, and wait. Record settled decisions in the Accepted Requirement and settled terms in `GLOSSARY.md`. Offer an ADR only when the domain-modeling criteria hold. |
| `diagnosing-bugs` | Capture a failing-before reproduction on the real surface, binary-search with runtime evidence, and test the shared premise directly after 2 failed fixes. |
| `tdd` / `implement` | Build in small vertical red-green behavioral slices behind the public seam; keep internal helpers private. |
| `code-review` | Spawn a read-only subagent with a **fresh context window** to review `git diff <base>...HEAD` on two axes: **Standards** (repo conventions, `CLAUDE.md`/`AGENTS.md`, types/architecture) and **Spec** (requirements + `Watch-outs Before Editing`). |
| `pr` | Draft a concise <1-minute PR body reusing `accept`'s `PR Evidence Block`; pause before pushing or opening a PR unless `auto-pr` or explicit pre-authorization is active (never auto-merge). |
| `retro` | List prioritized environment improvements directly: automated checks (lint/type/test/CI) for mechanical mistakes, `CODING_STANDARDS.md` rules for judgement calls, and navigation pointers or skill updates. |

## 4. Human Gates, Auto Override & Safety Rails

- **Plan Gate (default pause)**: enter only after the pre-gate stages meet their exit conditions. For `Feature`, `Align` is complete only when the `grill-with-docs` frontier is empty, settled decisions are recorded in the Accepted Requirement (and `GLOSSARY.md` or an ADR when needed), and the user confirms shared understanding. Then pause before editing product code and present root cause or design shape, affected files, seam/test plan, and live acceptance plan. A full design, API contract, affected-file list, or implementation plan is Plan Gate output, not Align output. Skip for `Tiny Change`, `Investigation`, Auto Override, or `auto-pr`.
- **Scope-change gate check**: re-evaluate Plan Gate skip conditions when scope changes. A new feature request inside an `Investigation` cannot reuse the investigation's Plan Gate bypass.
- **Unresolvable product or UX tradeoffs (always pause)**: pause whenever an experiment or prototype cannot settle the choice.
- **Irreversible actions (hard stop across all modes)**: `auto-pr` pre-authorizes pushing a feature/fix branch, opening/updating a PR, and marking it **Ready for Review** only after all gates pass with zero critical pre-merge `Attention` flags. **Merging PRs**, force-pushing shared branches, deploying, running destructive migrations, deleting user data, sending external messages, or breaking external contracts ALWAYS pause (unless explicitly pre-authorized outside `auto-pr`, and never auto-merge under `auto-pr`).
- **Blocking Stops in `auto-pr`**: pause cleanly (keep PR draft and emit `Resume State`) on (1) `2/2` unresolved blocking defect on the same gate or premise, (2) a `Bug Fix` that cannot be reproduced failing-before on the real surface (never guess a blind patch) or a `Base Defect` already broken on `main`, (3) unresolvable Spec or product ambiguity, (4) missing external credentials or access (`BLOCKED`), or (5) a critical pre-merge `Attention` flag from `/wrap-up`.
- **Safety Rails & Dead-End Escape Hatch**: never relax the finish condition, weaken assertions, or skip gates; fail closed (`INCONCLUSIVE` for unverified checks, `BLOCKED` for unreachable paths). On a `2/2` dead end, stop cleanly, revert unproductive scratch edits, and report what was tried, what was ruled out, and the exact blocker.

## 5. Closed-Loop Verification Gates & Remediation Back-Edge

Run the recipe's required gates in sequence without skipping:

`Clean` (`deslop`) -> `Review` (`code-review` or fallback) -> `Audit` (`audit-tests`) -> `Accept` (`accept`)

Carry `Watch-outs Before Editing` from `how-why` into `Review` and `Audit`, and carry `Surface Coverage Table` from `audit-tests` into `Accept`.

**Back-Edge on Any Gate Failure**:
If `Review` flags Spec/Standards defects, `Audit` returns `INSUFFICIENT` / `INCONCLUSIVE` on a core premise / `PASS WITH GAPS` (Must-Fix), `Accept` returns `FAIL` or locally fixable `BLOCKED`, `wrap-up` surfaces a critical pre-merge `Attention` flag, or post-PR CI/reviews fail:

1. Run `remediate` (`../remediate/SKILL.md`) to classify findings, fix root causes, and compute the **Evidence Invalidation Matrix**.
2. Resume from the **earliest invalidated gate** (e.g., delta `Review` on `<pre-remediate-sha>` -> `Audit` after localized product fixes, skipping full `Clean` and full base re-review; scoped `Clean` -> delta `Review` after broad product rewrites; `Audit` after test-only edits; `Accept` after env-only fixes; `Review` after docs-only edits). Decline subjective-only review smells instead of looping, and never carry stale `PASS` badges across modified code.
3. If `Accept` or `Audit` exposes stale or missing `verify-<app>` instructions, run `setup-verify` (Maintain or Create Mode) and re-run `Accept`.
4. **Loop Guard (max 2 rounds)**: allow at most 2 remediation rounds per gate or finding class. If two fixes fail on the same premise, execute a direct Premise Attack test; if blocked or unsolved at `2/2`, pause cleanly and escalate.

## 6. Pause / Resume State (Cross-Session Continuity)

Whenever pausing at the Plan Gate, an irreversible action, a `2/2` escalation, or a context limit, emit a compact **Resume State** block (or suggest `/handoff` if installed) so work resumes cleanly in a fresh window:

```text
Resume State:
- Goal & Recipe: ...
- Current Stage: ...
- Completed Gates & Evidence: ...
- Watch-outs / Open Findings / Blockers: ...
- Next Action: ...
```

## 7. Closing Delivery & Evolve Trigger

Present closing results using `wrap-up` structure:

1. **Verdict**: `PASS`, `PASS+NOTES`, `FAIL`, or `BLOCKED`.
2. **Plain Summary (<100 words)**: user-facing outcome, bugs fixed along the way, and existing visuals/screenshots.
3. **Decision Trail** (for Auto Override, `auto-pr`, or multi-step runs): compact table of key choices, reasons, evidence pointers, and outcomes (omit for short single-step runs).
4. **Evidence & PR Snippet**: `PR Evidence Block` ready for `/pr` (or `N/A` for read-only runs).
5. **Decisions Waiting on You**: pending human calls with recommendation, user impact, evidence, and risk (omit if none).
6. **Attention**: 2 to 4 concrete risk flags from an independent **fresh context window** review of actual session work and evidence (or `No flags`).
7. **Evolve Trigger (Conditional)**: if this run needed any remediation round, logged non-empty `Attention` flags, surfaced `Follow-Up Leverage` or `Uncovered Scope`, hit `verify-<app>` drift, or repeated a repo mistake, close with one paste-ready prompt for `/retro` (and `/setup-verify` if guide maintenance is needed) naming those exact items.
