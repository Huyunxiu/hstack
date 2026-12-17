---
name: remediate
description: "Fix findings from review, test audit, live acceptance, Attention flags, CI, or PR reviews and compute which gates must re-run."
disable-model-invocation: true
---

# Remediate

Close the loop after any gate or review failure by fixing findings at the root cause, refusing criterion weakening, and computing which prior verification evidence is now stale.

## Accepted Finding Sources

- `/code-review` (Standards or Spec violations)
- `/audit-tests` (`Must Fix Before Merge` items or `UNPROVEN` core premises)
- `/accept` (`FAIL` or locally fixable `BLOCKED` findings)
- `/wrap-up` (critical `Attention` flags raised before merge)
- CI check failures and PR review or bot comments

## Rules

1. **Fix at the root cause**: address the underlying defect, gap, or missing boundary check. Never weaken assertions, relax acceptance criteria, silence type or lint rules, or add symptom-only guards for impossible states.
2. **Write accepted clarifications back**: when a user resolves a `Spec or Design Ambiguity`, write the agreed behavior and non-goals into the **Accepted Requirement** (the linked issue, repository spec, or requirement file) before you resume review or acceptance. Pass that record, not a chat summary or a prompt paraphrase, to the next gate.
3. **Respect prior constraints**: keep `Watch-outs Before Editing` from `/how-why` (if present) in force and scope edits strictly to confirmed findings.
4. **Retry budget and Premise Attack**: allow at most 2 remediation rounds on the same gate or finding class. If two fixes fail on the same premise, stop patching, write that shared premise down explicitly, and run a minimal direct test against it before attempting anything else. If the premise holds false or remains blocked, stop cleanly and escalate to the user.

## Steps

### 1. Triage Every Finding

Classify each incoming item into one of six classes before editing:

- **`Product Defect`**: real bug, wrong behavior, or unmet requirement -> apply the smallest root-cause fix plus a focused behavioral regression test.
- **`Missing or Weak Test`**: false-green test, tautological assertion, excessive mocking, or unverified blast radius contract -> add or tighten a behavioral test or executable L4 script.
- **`Spec or Design Ambiguity`**: requirements conflict, unclear priority, or a product/UX tradeoff no experiment can settle -> stop and escalate to the user (or Alignment) instead of guessing.
- **`Environment or Prerequisite Blocker`**: stale build, missing local seed/env var, or drifted `verify-<app>` guide -> fix local setup or route guide drift to `/setup-verify` (Maintain Mode); escalate external credentials, permissions, or third-party access.
- **`Base Defect (main or another branch)`**: the failing check is already broken on the base branch, or on a branch this one merely merged -> do not patch it here. Compare with the base branch's recent runs for the same check, fix it on the base in its own PR, then rebase.
- **`Non-Blocking Note or Disputed Comment`**: low-value style nit, subjective `/code-review` judgement-call smell (with no real defect or documented standard violation), or mistaken review/bot comment -> decline explicitly with `file:line` or runtime evidence instead of opening another fix round.

### 2. Apply Fixes and Local Checks

- Implement minimal root-cause changes for confirmed `Product Defect`, `Missing or Weak Test`, and local `Environment or Prerequisite Blocker` items.
- Run typecheck, linter, targeted behavioral tests, and the failing reproduction (if applicable) to confirm every addressed finding passes locally.
- For a failing CI check, download the run artifacts and read the failure's own page snapshot or trace first; an accessible-name or moved-control mismatch is visible there, not in the log line.

### 3. Compute Evidence Invalidation Matrix (Mandatory)

Determine which earlier gates became stale based on the actual files touched:

| What Changed | Invalidated Gates | Earliest Re-run Entry Point |
| :--- | :--- | :--- |
| Localized product fix (targeted fix after an initial `/code-review` pass, including `/implement`'s built-in review) | `Review` (delta `/code-review <pre-remediate-sha>` only), `Audit` (`/audit-tests`), `Accept` (`/accept`) | Delta `/code-review <pre-remediate-sha>` -> `/deslop` (once, if not yet cleaned) -> `/audit-tests` (never nest `/deslop` inside each `cr <-> remediate` round and never re-review the full base diff) |
| Broad product code change (new module, rewrite, or multi-file refactor) | `Clean` (scoped `/deslop`), `Review` (delta `/code-review <pre-remediate-sha>`), `Audit` (`/audit-tests`), `Accept` (`/accept`) | Start at `/deslop` (scoped to remediation diff) -> delta `/code-review <pre-remediate-sha>` |
| Only test files changed | `Audit` (`/audit-tests`); plus `Accept` (`/accept`) only if fixtures or runtime harnesses changed | Start at `Audit` (with light cleanup on touched test files only if needed); never re-run `/code-review` |
| Only docs or PR text changed | `Clean` (prose), `Review` (docs); plus `Accept` (`/accept`) only if runnable commands or guides changed | Start at `Clean` (prose) -> `Review` |
| Only local `verify-<app>` guide changed | Guide proof only | Run `/setup-verify` (Maintain Mode) -> `Accept` |
| Only environment or prerequisite changed (zero repo edits) | Previous blocked/stale live run | Re-run `Accept` (`/accept`) only |
| The base branch moved (rebase or merge of `main`) | CI checks only | Rebase onto the base and push; PR checks run on the merge commit |

**Anti-Loop Rule**: Never re-run full `/code-review <base>` after a remediation pass (fresh subagents reviewing untouched branch lines invent new subjective smells and cause infinite polishing loops), and never nest `/deslop` inside every `cr <-> remediate` iteration (run `/deslop` once after CR converges and before `/audit-tests`). Always scope follow-up review to `<pre-remediate-sha>`, decline subjective-only smells and advance to `/audit-tests` once Spec defects and hard standard violations are cleared, and stop at `2/2` on the same finding class to verify the `Accepted Requirement` or shared premise instead of starting round 3.

## Output Format (`Remediation Report`)

1. **Findings Table**: Finding | Source | Class | Action Taken or Evidence-Backed Decline | Verification Output.
2. **Files Changed**: grouped by category (product / tests / docs / verify guide / none).
3. **Invalidated Gates & Re-run Entry Point**: exact gates invalidated by the matrix above and the single step to resume from.
4. **Round Counter & Escalations**: current round (`1/2` or `2/2` per gate/finding class), any Premise Attack result, and any item waiting on human judgment or external access.
5. **Recommended Next Step**: name the exact slash command for `Re-run Entry Point` (or `/wrap-up` if `Round Counter` hits `2/2` on the same premise or an external/spec blocker remains) and provide one paste-ready prompt naming the exact `<pre-remediate-sha>`, changed files, or checks to re-verify incrementally.

## Handoff Contract

- **Consumes**: findings from `/code-review`, `/audit-tests`, `/accept`, critical `/wrap-up` `Attention` flags, CI, or PR reviews, plus `Watch-outs Before Editing` from `/how-why` if present.
- **Produces**: `Remediation Report` with `Invalidated Gates` and `Re-run Entry Point`.
- **Next**: resume the loop from the stated `Re-run Entry Point`; if `Round Counter` hits `2/2` on the same premise or an external/spec blocker remains, stop cleanly and surface to the user via `/wrap-up`.
