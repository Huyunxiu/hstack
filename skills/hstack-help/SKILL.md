---
name: hstack-help
description: "Closed-loop router mapping all stages, back-edges, and recipes across mattpocock/skills and hstack."
disable-model-invocation: true
---

# hstack Help

Route any engineering situation to the exact next command or feedback edge across `mattpocock/skills` and `hstack`.

This is a **router**: inspect the user's current state, read the target skill's `SKILL.md` before recommending a step or shortcut, and give the user the next slash command plus a ready-to-send prompt. Never invoke user-invoked skills directly via the `Skill` tool; keep the human in control.

## Entry Points

- **`/hstack-help`**: step-by-step manual router (recommends the exact next command or back-edge).
- **`/hstack-mode`**: recipe orchestrator (frames goal, runs the matching recipe, pauses at Plan Gate by default, runs autonomously with `auto`, or runs all gates up to PR Ready for Review without merging under `auto-pr`).

## The Closed Loop (`mattpocock/skills` + `hstack`)

### Forward Chain (1 to 9)
1. **Understand** -> `/how-why` (`hstack`): read-only runtime mechanics and git/PR archaeology; produces `Watch-outs Before Editing`.
2. **Align** -> `/grill-with-docs` (`matt`), plus `/wayfinder`, `/prototype`, or `/research` (`matt`): turn `Watch-outs` and goals into `GLOSSARY.md` and ADRs. Keep one **Accepted Requirement**: when a user clarification changes behavior or non-goals, record it in the linked issue or repository spec. `/code-review` and `/accept` consume that record, not a chat summary.
3. **Build & Initial Review** -> `/to-spec` -> `/to-tickets` -> `/implement` or `/implement-spec` (`matt`), which drive `/tdd` and an initial `/code-review` (keep draft PRs draft until `/audit-tests` and `/accept` pass). For hard defects or manual slices without built-in review, use `/diagnosing-bugs` or `/tdd` (`matt`). If initial CR flags hard Spec or Standards defects, converge via `/remediate` -> delta `/code-review <pre-remediate-sha>` before moving on.
4. **Clean** -> `/deslop` (`hstack`): run once after CR converges and before `/audit-tests` (never inside every `cr <-> remediate` iteration) to strip AI bloat, narrating comments, unsafe suppressions, and prose slop. Next step: if Stage 3 ran `/implement` or `/implement-spec`, jump straight to `5. Audit` when cleanup only removed comments, prose, or dead lines (run one delta `/code-review <pre-deslop-sha>` only if structural or suppression fixes ran); if Stage 3 did not run `/code-review`, run `/code-review <base>` -> `5. Audit`.
5. **Audit** -> `/audit-tests` (`hstack`): check surface match, counterfactual test effectiveness, blast radius evidence ladder, and 7-point benchmark validity.
6. **Accept** -> `/accept` (`hstack`), backed by `/setup-verify` (`hstack`): live end-to-end verification producing verdict and `PR Evidence Block`.
7. **Ship** -> `/pr` (`matt`): open PR reusing `PR Evidence Block`.
8. **Wrap Up** -> `/wrap-up` (`hstack`): <100-word summary, pending decisions, and independent fresh-context `Attention` risk audit.
9. **Evolve** -> `/retro` (`matt`), plus periodic `/improve-codebase-architecture` (`matt`).

### Back-Edges and Feedback Loops
- **Gate / CI / Attention Back-Edge**: any defect or gap from `/code-review`, `/audit-tests` (`Must Fix` / `INSUFFICIENT` / `UNPROVEN`), `/accept` (`FAIL` / local `BLOCKED`), `/wrap-up` critical `Attention` flags, or CI / PR reviews -> run **`/remediate`** (`hstack`) -> apply its **Evidence Invalidation Matrix** -> resume at the earliest invalidated gate. Four CR anti-loop guardrails apply: (1) localized product fixes run delta `/code-review <pre-remediate-sha>` only, never full `/code-review <base>`; (2) decline subjective-only Fowler smells once Spec defects and documented standard violations are zero; (3) never nest `/deslop` inside each `cr <-> remediate` round (use scoped `/deslop` only on broad multi-file rewrites); (4) enforce a hard cap of 2 rounds per gate or finding class (stop and verify `Accepted Requirement` or run Premise Attack instead of round 3), and test-only fixes from `/audit-tests` re-run `/audit-tests` without re-running `/code-review`.
- **Verification Drift Loop**: `/accept` or `/audit-tests` spots stale or missing verification steps -> run **`/setup-verify`** (`hstack`, Maintain or Create Mode; scope upkeep to affected features) -> re-run `/accept`.
- **Evolution Feedback Loop**: `/wrap-up` `Attention` flags + `/audit-tests` `Follow-Up Leverage` + `/accept` `Uncovered Scope` + `/deslop` deferred constraint proposals -> feed into **`/retro`** (`matt`) to upgrade automated checks, coding standards, navigation pointers, skills, and `verify-<app>` for the next cycle.

## Quick Situation Router (All 9 `hstack` Skills + `matt`)

| Situation | Recommended Next Command | Source |
| :--- | :--- | :--- |
| About to edit unfamiliar or legacy code | `/how-why <target>` | `hstack` |
| Ready to align requirements, glossary, or ADRs | `/grill-with-docs` | `matt` |
| Hard or intermittent bug with unclear root cause | `/diagnosing-bugs` | `matt` |
| Finished `/implement(-spec)` + CR convergence, or finished manual edits; diff has bloat, comments, unsafe suppressions, or prose slop | `/deslop` | `hstack` |
| Unreviewed diff needs full Standards + Spec review (`<base>`), or post-`/remediate` / structural `/deslop` fixes need incremental review (`<pre-*-sha>`) | `/code-review <ref>` | `matt` |
| Tests pass; need surface match, blast radius, or perf audit | `/audit-tests` | `hstack` |
| Need live running-app acceptance proof before PR | `/accept` | `hstack` |
| Gate, CI, PR review, or `Attention` flagged defects/gaps | `/remediate` | `hstack` |
| Repeating manual launch/drive checks or `verify-*` drifted | `/setup-verify` | `hstack` |
| Ready to open PR using `/accept`'s `PR Evidence Block` | `/pr` | `matt` |
| Ready to brief the user + run `Attention` risk audit | `/wrap-up` | `hstack` |
| Friction, `Attention` flags, or repeated repo mistakes occurred | `/retro` | `matt` |
| Want one command to run a gated, autonomous, or auto-to-PR recipe end to end | `/hstack-mode` (`auto` or `auto-pr`) | `hstack` |

## Choosing Rigor (7 Named Recipes)

| Recipe | Stages to Run |
| :--- | :--- |
| `Tiny Change` | `/implement` (includes initial CR) or direct edit -> light `/deslop` (optional) -> (`/code-review` if direct edit) -> targeted live/command check -> `/pr` / `/wrap-up` |
| `Investigation` | `/how-why` -> `/wrap-up` (edit zero product files) |
| `Bug Fix` | `/how-why` (if unfamiliar) -> `/diagnosing-bugs` -> fix + regression test -> `/deslop` -> `/code-review` -> `/audit-tests` -> `/accept` -> `/pr` -> `/wrap-up` -> `/retro` (if tricky) |
| `Feature` | `/how-why` (if unfamiliar) -> `/grill-with-docs` -> `/to-spec` + `/to-tickets` (if multi-session) -> `/implement` or `/implement-spec` (keep PR draft; converge hard CR findings first) -> `/deslop` (delta `/code-review` only if structural/suppression fixes) -> `/audit-tests` -> `/accept` -> `/pr` -> `/wrap-up` -> `/retro` |
| `Refactoring` | `/how-why` -> pin observable behavior -> subtract dead code -> incremental units -> `/deslop` -> `/code-review` -> `/audit-tests` -> `/accept` -> `/pr` -> `/wrap-up` |
| `Performance` | `/how-why` -> profile limiter & baseline -> optimize -> `/deslop` -> `/code-review` -> `/audit-tests` (7-point benchmark check) -> `/accept` -> `/pr` -> `/wrap-up` |
| `Docs / Verify Setup` | Docs: verify repo paths -> draft concise doc -> `/deslop` (prose) -> `/wrap-up`. Verify guide: `/setup-verify` -> `/accept` |

Placement of `/deslop`: after `/implement` or `/implement-spec`, converge hard CR findings first (via `/remediate` + delta `/code-review <pre-remediate-sha>`), then run `/deslop` once before `/audit-tests` (skipping re-review unless structural or suppression fixes ran). On unreviewed paths (`/tdd`, `/diagnosing-bugs`, `/hstack-mode`), run `/deslop` -> `/code-review <base>` -> `/audit-tests`. For deeper branch disciplines (`feature`, `bug-fix`, `refactoring`, `performance`, `forensics`, `visual-parity`, `interrogate`, `custom-workflow`), `/hstack-mode` loads matching guides on demand from `skills/hstack-mode/recipes/`.

## Standalone Fallbacks (When `mattpocock/skills` Is Not Installed)

If a `mattpocock/skills` command above is absent, keep moving without breaking the loop:
- Missing `/grill-with-docs`: run the interview by rounds. Ask the whole frontier, number every question, give a recommended answer, and wait. Record settled decisions in the Accepted Requirement and settled terms in `GLOSSARY.md`.
- Missing `/diagnosing-bugs`: repro failing-before on the real surface, binary-search with runtime evidence, test shared premise after 2 failures.
- Missing `/tdd` or `/implement`: build in small vertical red-green behavioral slices behind the public seam.
- Missing `/code-review`: use a fresh-context read-only subagent to review `git diff <base>...HEAD` across Standards and Spec.
- Missing `/pr` or `/retro`: write a concise <1-minute PR body reusing `/accept`'s `PR Evidence Block` for PRs; without `/retro`, list prioritized automated checks (lint/type/test/CI), coding standards, or navigation-pointer improvements directly.

## Phase Boundaries & Pausing Mid-Loop

When context nears its smart limit or work spans sessions, choose explicitly at a phase boundary (`Continue`, `/clear`, `/compact`, `/handoff`, or `Subagent` for heavy reads/reviews) and write a compact **Resume State** (`Goal & Recipe | Current Stage | Completed Gates & Evidence | Open Findings/Blockers | Next Step`) before pausing.

## Output

State the user's current stage and recipe, name the exact next slash command (plus any triggered back-edge like `/remediate` or `/setup-verify`), and provide a ready-to-paste one-line prompt.
