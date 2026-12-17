---
name: dev-loop
description: "Closed-loop router mapping all stages, back-edges, and recipes across mattpocock/skills and hstack."
disable-model-invocation: true
---

# Dev Loop

Route any engineering situation to the exact next command or feedback edge across `mattpocock/skills` and `hstack`.

This is a **router**: inspect the user's current state, read the target skill's `SKILL.md` before recommending a step or shortcut, and give the user the next slash command plus a ready-to-send prompt. Never invoke user-invoked skills directly via the `Skill` tool; keep the human in control.

## Entry Points

- **`/dev-loop`**: step-by-step manual router (recommends the exact next command or back-edge).
- **`/hstack-mode`**: human-gated recipe orchestrator (frames goal, runs the matching recipe, pauses at Plan Gate, enforces gates and remediation loops, wraps up).
- **`/hstack-auto-mode`**: autonomous recipe orchestrator (locks checkable finish condition, executes end to end with bounded remediation loops, pauses only on hard stops).

## The Closed Loop (`mattpocock/skills` + `hstack`)

### Forward Chain (0 to 10)
0. **Frame** (optional) -> `/sharpen` or `/reframe` (`hstack`): sharpen a shallow prompt or surface expert domain terms before diving in.
1. **Understand** -> `/how-why` (`hstack`): read-only runtime mechanics and git/PR archaeology; produces `Watch-outs Before Editing`.
2. **Align** -> `/grill-with-docs` (`matt`), plus `/wayfinder`, `/prototype`, or `/research` (`matt`): turn `Watch-outs` and goals into `GLOSSARY.md` and ADRs. Keep one **Accepted Requirement**: when a user clarification changes behavior or non-goals, record it in the linked issue or repository spec. `/code-review` and `/accept` consume that record, not a chat summary.
3. **Build** -> `/to-spec` -> `/to-tickets` -> `/implement` or `/implement-spec` + `/tdd` (`matt`), or `/diagnosing-bugs` (`matt`) for hard defects. Note: `/implement` and `/implement-spec` already run an internal `/code-review` at the end (and `/implement-spec` may mark an existing draft PR ready for review, so keep PRs draft until `/audit-tests` and `/accept` pass).
4. **Clean** -> `/deslop` (`hstack`): strip AI bloat, narrating comments, unsafe suppressions, and prose slop.
5. **Review** -> `/code-review` (`matt`): two-axis Standards + Spec diff review. Shortcut when Stage 3 used `/implement` or `/implement-spec`: skip repeating full `/code-review` if `/deslop` only removed comments, prose, or dead lines (go straight to `6. Audit`); run a delta `/code-review <pre-deslop-sha>` only if `/deslop` made structural or suppression fixes.
6. **Audit** -> `/audit-tests` (`hstack`): check surface match, counterfactual test effectiveness, blast radius evidence ladder, and 7-point benchmark validity.
7. **Accept** -> `/accept` (`hstack`), backed by `/setup-verify` (`hstack`): live end-to-end verification producing verdict and `PR Evidence Block`.
8. **Ship** -> `/pr` (`matt`, shaped with `/technical-writing` when needed): open PR reusing `PR Evidence Block`.
9. **Wrap Up** -> `/wrap-up` (`hstack`): <100-word summary, pending decisions, and independent fresh-context `Attention` risk audit.
10. **Evolve** -> `/retro` (`matt`) + `/reflect` (`hstack`), plus periodic `/improve-codebase-architecture` (`matt`).

### Back-Edges and Feedback Loops
- **Gate / CI / Attention Back-Edge**: any defect or gap from `/code-review`, `/audit-tests` (`Must Fix` / `INSUFFICIENT` / `UNPROVEN`), `/accept` (`FAIL` / local `BLOCKED`), `/wrap-up` critical `Attention` flags, or CI / PR reviews -> run **`/remediate`** (`hstack`) -> apply its **Evidence Invalidation Matrix** -> resume at the earliest invalidated gate (max 2 rounds per finding class before escalating). For localized fixes after an initial `/code-review`, decline subjective-only judgement-call smells and resume with delta `/code-review <pre-remediate-sha>` -> `/audit-tests` (never re-run full `/code-review <base>` or full `/deslop`, avoiding endless polishing loops).
- **Verification Drift Loop**: `/accept` or `/audit-tests` spots stale or missing verification steps -> run **`/setup-verify`** (`hstack`, Maintain or Create Mode) -> re-run `/accept`.
- **Evolution Feedback Loop**: `/wrap-up` `Attention` flags + `/audit-tests` `Follow-Up Leverage` + `/accept` `Uncovered Scope` + `/deslop` deferred constraint proposals -> feed into **`/reflect`** (`hstack`) + `/retro` (`matt`) to upgrade skills, lints, types, tests, and `verify-<app>` for the next cycle.

## Quick Situation Router (All 14 `hstack` Skills + `matt`)

| Situation | Recommended Next Command | Source |
| :--- | :--- | :--- |
| Prompt feels shallow or missing an objective bar | `/sharpen` | `hstack` |
| Idea feels fuzzy or lacks exact domain terminology | `/reframe` | `hstack` |
| About to edit unfamiliar or legacy code | `/how-why <target>` | `hstack` |
| Ready to align requirements, glossary, or ADRs | `/grill-with-docs` | `matt` |
| Hard or intermittent bug with unclear root cause | `/diagnosing-bugs` | `matt` |
| Finished coding; diff has bloat, comments, or prose slop | `/deslop` | `hstack` |
| Diff is clean; need Standards + Spec static review (skip if `/implement` already reviewed and `/deslop` was comments/prose/dead-code only -> go to `/audit-tests`) | `/code-review <base>` | `matt` |
| Tests pass; need surface match, blast radius, or perf audit | `/audit-tests` | `hstack` |
| Need live running-app acceptance proof before PR | `/accept` | `hstack` |
| Gate, CI, PR review, or `Attention` flagged defects/gaps | `/remediate` | `hstack` |
| Repeating manual launch/drive checks or `verify-*` drifted | `/setup-verify` | `hstack` |
| Writing or reviewing READMEs, RFCs, technical docs, or PR text | `/technical-writing` | `hstack` |
| Ready to open PR using `/accept`'s `PR Evidence Block` | `/pr` | `matt` |
| Ready to brief the user + run `Attention` risk audit | `/wrap-up` | `hstack` |
| Friction, `Attention` flags, or repeated repo mistakes occurred | `/reflect` or `/retro` | `hstack` / `matt` |
| Want one command to run a gated or autonomous recipe end to end | `/hstack-mode` or `/hstack-auto-mode` | `hstack` |

## Choosing Rigor (7 Named Recipes)

| Recipe | Stages to Run |
| :--- | :--- |
| `Tiny Change` | `/implement` (or direct edit) -> light `/deslop` -> `/code-review` -> targeted live/command check -> `/pr` / `/wrap-up` |
| `Investigation` | `/how-why` -> `/wrap-up` (edit zero product files) |
| `Bug Fix` | `/how-why` (if unfamiliar) -> `/diagnosing-bugs` -> fix + regression test -> `/deslop` -> `/code-review` -> `/audit-tests` -> `/accept` -> `/pr` -> `/wrap-up` -> `/reflect` (if tricky) |
| `Feature` | `/how-why` -> `/grill-with-docs` -> `/to-spec` + `/to-tickets` (if multi-session) -> `/implement` (`+ /tdd`) -> `/deslop` -> `/code-review` -> `/audit-tests` -> `/accept` -> `/pr` -> `/wrap-up` -> `/reflect` |
| `Refactoring` | `/how-why` -> pin observable behavior -> subtract dead code -> incremental units -> `/deslop` -> `/code-review` -> `/audit-tests` -> `/accept` -> `/pr` -> `/wrap-up` |
| `Performance` | `/how-why` -> profile limiter & baseline -> optimize -> `/deslop` -> `/code-review` -> `/audit-tests` (7-point benchmark check) -> `/accept` -> `/pr` -> `/wrap-up` |
| `Docs / Verify Setup` | Docs: verify repo paths -> `/technical-writing` -> `/deslop` (prose) -> `/wrap-up`. Verify guide: `/setup-verify` -> `/accept` |

When `Build` ran `/implement` or `/implement-spec` (which already include `/code-review`), still run `/deslop`, then jump directly to `/audit-tests` if cleanup only removed comments, prose, or dead lines (or run a delta `/code-review <pre-deslop-sha>` if `/deslop` applied structural or suppression fixes).

## Standalone Fallbacks (When `mattpocock/skills` Is Not Installed)

If a `mattpocock/skills` command above is absent, keep moving without breaking the loop:
- Missing `/grill-with-docs`: align goal, boundaries, data shapes, and edge cases directly (update `GLOSSARY.md`/ADRs if present).
- Missing `/diagnosing-bugs`: repro failing-before on the real surface, binary-search with runtime evidence, test shared premise after 2 failures.
- Missing `/tdd` or `/implement`: build in small vertical red-green behavioral slices behind the public seam.
- Missing `/code-review`: use a fresh-context read-only subagent to review `git diff <base>...HEAD` across Standards and Spec.
- Missing `/pr` or `/retro`: apply `/technical-writing` + `/accept`'s `PR Evidence Block` for PRs, and `/reflect` for retros.

## Phase Boundaries & Pausing Mid-Loop

When context nears its smart limit or work spans sessions, choose explicitly at a phase boundary (`Continue`, `/clear`, `/compact`, `/handoff`, or `Subagent` for heavy reads/reviews) and write a compact **Resume State** (`Goal & Recipe | Current Stage | Completed Gates & Evidence | Open Findings/Blockers | Next Step`) before pausing.

## Output

State the user's current stage and recipe, name the exact next slash command (plus any triggered back-edge like `/remediate` or `/setup-verify`), and provide a ready-to-paste one-line prompt.
