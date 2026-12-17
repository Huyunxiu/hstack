---
name: hstack-mode
description: "Human-gated recipe orchestrator that frames, plans, confirms, builds, gates with remediation loops, and wraps up."
disable-model-invocation: true
---

# hstack Mode

Human-gated end-to-end orchestrator. Frame the goal, run the matching named recipe across `hstack` and `mattpocock/skills`, pause at human gates before editing or irreversible writes, enforce verification gates with bounded remediation loops, and close with plain-language reporting plus evolution prompts.

## 1. Frame the Goal & Optional Sharpening

Restate in 2 to 4 plain sentences:

- The user's goal.
- The smallest sound change that satisfies it.
- The explicit, checkable finish condition (pass or fail on real behavior, never "it compiles").

If the request feels shallow or domain terms are fuzzy before coding, resolve and apply `sharpen` (`../sharpen/SKILL.md`) or `reframe` (`../reframe/SKILL.md`) first and confirm the sharpened brief with the user.

## 2. Select a Named Recipe

Pick one recipe and copy its stages into your working checklist before modifying files:

| Recipe | When to Use | Stages |
| :--- | :--- | :--- |
| `Tiny Change` | Single-file fix or typo with clear local check | Build -> Clean (light) -> Review (quick) -> Targeted Live/Command Check -> Wrap Up |
| `Investigation` | Read-only diagnosis, architecture walkthrough, or history check | Understand (`how-why`) -> Wrap Up (edit zero product files) |
| `Bug Fix` | Defect or regression with unclear or clear cause | Understand (if unfamiliar) -> Repro & Root Cause (`diagnosing-bugs` fallback) -> **Plan Gate** -> Fix + Regression Test -> Clean -> Review -> Audit -> Accept -> Ship -> Wrap Up -> Evolve Check |
| `Feature` | New behavior or multi-module capability | Understand (`how-why`) -> Align (`grill-with-docs` fallback; `GLOSSARY.md`/ADR; prototype forks) -> **Plan Gate** -> Build (`tdd` vertical slices; `to-spec` + `to-tickets` if large) -> Clean -> Review -> Audit -> Accept -> Ship -> Wrap Up -> Evolve Check |
| `Refactoring` | Structural cleanup preserving external behavior | Understand -> Pin observable behavior -> Subtract dead weight -> **Plan Gate** -> Incremental units + parity checks -> Clean -> Review -> Audit -> Accept -> Ship -> Wrap Up -> Evolve Check |
| `Performance` | Speedup, latency, memory, or throughput claim | Understand -> Profile limiter + baseline -> **Plan Gate** -> Optimize -> Clean -> Review -> Audit (mandatory 7-point benchmark check) -> Accept (E2E measurement) -> Ship -> Wrap Up -> Evolve Check |
| `Docs / Verify Setup` | README/RFC/PR docs OR repeatable live verification guide | Docs: Understand (verify real paths) -> `technical-writing` -> Clean (prose) -> Verify links/commands -> Wrap Up. Harness: `setup-verify` (proven E2E) -> Wrap Up |

## 3. Skill Resolution & Standalone Fallbacks

Never call the `Skill` tool on user-invoked skills. Resolve each step's `SKILL.md` on disk in order (`../<name>/SKILL.md`, `.agents/skills/<name>/SKILL.md`, `~/.claude/skills/<name>/SKILL.md`, `~/.agents/skills/<name>/SKILL.md`) and follow its full checklist and `Handoff Contract`.

Keep one **Accepted Requirement** for review and acceptance: the linked issue, repository spec, or requirement file. When a user clarification changes behavior or non-goals, write it into that record before the gate. Pass that same source pointer, not a condensed paraphrase, to both the review and accept subagents.

For independent read-only stages (`how-why`, `deslop` Phase 1, `code-review`, `audit-tests`, `accept`, and `wrap-up` Attention), dispatch a subagent with a **fresh context window** carrying the resolved `SKILL.md` path, diff/spec pointers, and `Watch-outs Before Editing` from `how-why`.

During Build, drive `tdd` vertical slices directly rather than running `implement` or `implement-spec`'s bundled `code-review` and PR-ready tail. This preserves `Build -> Clean -> Review -> Audit -> Accept` without duplicate reviews or marking a draft PR ready before `Audit` and `Accept` pass. If resuming after `implement` already ran, run `deslop` and apply its post-`implement` shortcut (jump to `Audit` if cleanup only removed comments, prose, or dead lines; run delta `code-review <pre-deslop-sha>` if structural or suppression fixes ran).

If a paired skill (such as `mattpocock/skills`) is not installed locally, use its inline fallback below:

| Missing Skill | Inline Fallback Behavior |
| :--- | :--- |
| `grill-with-docs` | Clarify goal, boundaries, data shape, and edge cases; update `GLOSSARY.md` or ADRs if the repository maintains them. |
| `diagnosing-bugs` | Capture a failing-before reproduction on the real surface, binary-search with runtime evidence, and test the shared premise directly after 2 failed fixes. |
| `tdd` / `implement` | Build in small vertical red-green behavioral slices behind the public seam; keep internal helpers private. |
| `code-review` | Spawn a read-only subagent with a **fresh context window** to review `git diff <base>...HEAD` on two axes: **Standards** (repo conventions, `CLAUDE.md`/`AGENTS.md`, types/architecture) and **Spec** (requirements + `Watch-outs Before Editing`). |
| `pr` | Draft a <1-minute PR body using `technical-writing` clarity rules and `accept`'s `PR Evidence Block`; pause before pushing or opening a PR. |
| `retro` | Run `reflect` Track 1 + Track 2 directly. |

## 4. Human Gates (When to Pause)

- **Plan Gate (default pause)**: pause after Understand/Align and before editing product code to present root cause or design shape, affected files, seam/test plan, and live acceptance plan. Skip only for `Tiny Change`, `Investigation`, or explicit user override.
- **Unresolvable product or UX tradeoffs**: pause when an experiment or prototype cannot settle the choice.
- **Irreversible actions**: always pause before pushing shared branches, force-pushing, opening or merging PRs if not yet requested, deploying, running destructive migrations, deleting user data, or breaking external contracts.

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
3. **Evidence & PR Snippet**: `PR Evidence Block` ready for `/pr` (or `N/A` for read-only runs).
4. **Decisions Waiting on You**: pending human calls with recommendation, user impact, evidence, and risk (omit if none).
5. **Attention**: 2 to 4 concrete risk flags from an independent **fresh context window** review of actual session work and evidence (or `No flags`).
6. **Evolve Trigger (Conditional)**: if this run needed any remediation round, logged non-empty `Attention` flags, surfaced `Follow-Up Leverage` or `Uncovered Scope`, hit `verify-<app>` drift, or repeated a repo mistake, close with one paste-ready prompt for `/reflect` (and `/setup-verify` if guide maintenance is needed) naming those exact items.
