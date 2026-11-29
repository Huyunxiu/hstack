---
name: remediate
description: "Triage review findings, dispatch fixes to fresh contexts, and re-prove each gate against the current diff."
disable-model-invocation: true
---

# Remediate

Turn findings from `/code-review`, `/audit-tests`, and `/accept` into the smallest set of code changes, then re-establish evidence only for the diff that exists now.

Remediation is a state transition, not a cleanup pass: every edit invalidates the evidence produced on the previous diff.

## Scope

1. Consume findings from a gate, a findings file, or a list the user pastes. When the origin is not a gate, still classify and fix them, but say in the output that no review pass produced them.
2. Pin the base and compute the fingerprint of the diff the findings were made against:
   `git diff $(git merge-base <base> HEAD)...HEAD | shasum -a 256` (use `sha256sum` on Linux).
3. Record that fingerprint as `F0` before the first edit. A finding whose verdict was produced on a different fingerprint is `STALE` and must not be consumed.

## 1. Build the Finding Register

One row per finding, with: ID, source (`code-review` Standards, `code-review` Spec, `audit-tests`, `accept`), severity as reported, claim, `file:line` or command evidence, and disposition.

A finding with no traceable claim or observable surface is not actionable. Send it back to its gate instead of guessing what it meant.

## 2. Assign a Disposition

Every finding ends in exactly one disposition. Unclassified findings may not proceed.

| Finding shape | Disposition | Action |
| :--- | :--- | :--- |
| Spec gap: missing, partial, or misimplemented requirement | `FIX` | Change behavior at the seam the spec names |
| Spec itself is wrong while the code matches it | `AMEND SPEC` | Return to `/to-spec` or `/grill-with-docs`; do not edit the code |
| Seam or module shape is wrong | `REDESIGN` | Return to `/prototype` or `/to-spec`; do not write more code first |
| Hard violation of a documented repo standard | `FIX` | Cite the standard in the change note |
| `audit-tests` Must Fix Before Merge | `FIX` | Add the real check, or the behavior it demands |
| `accept` FAIL finding | `FIX` | Reproduce first, then fix the defect |
| Baseline smell or minor UX note | `FIX NOW` or `FOLLOW-UP` | Fix only when inside this diff and cheap |
| `audit-tests` Follow-Up Leverage | `FOLLOW-UP` | Record target and owner; no code change |
| `UNPROVEN` core safety fact | `EVIDENCE` | Add an executable check, or delete the claim |
| Finding is wrong, or a repo standard overrides it | `REJECT` | Record the reason and who decided |

- `AMEND SPEC` and `REDESIGN` end the current round and re-enter Spec. They are not code fixes, so never record them as `FIX`.
- Never silently drop a finding. `REJECT` and `FOLLOW-UP` both need a written reason.
- Never lower a severity to leave the loop. A blocker stays a blocker.
- Do not expand scope because a nearby problem looks interesting. New findings join the register; they do not join the current fix.

## 3. Fix in Small Batches

1. Dispatch each batch to a fixer subagent with a **fresh context window**. Give it only the finding rows for that batch, the diff base, the target seam, and the relevant standards. Do not pass the review discussion or the author's rationale.
2. One finding, one change. Group only findings that share a seam.
3. The fixer returns the `file:line` of each change and the command it ran. A fixer may not mark its own work `FIXED`.

## 4. Prove Each Fix Against Its Own Finding

Re-run the check that produced the finding: the same audit command, the failing acceptance path, the cited standard. "The code changed" is not evidence.

Record per finding: the command run, the observed output, and the resulting status (`FIXED`, `EVIDENCE-ADDED`, `FOLLOW-UP`, `REJECTED`, `SPEC-AMENDED`, `REDESIGNED`, `OPEN`).

## 5. Recompute the Fingerprint and Invalidate

Compute `F1` after the last edit. Every gate verdict whose fingerprint is not `F1` is `STALE`.

| What changed | Invalidated gates |
| :--- | :--- |
| Production code | `/deslop`, `/code-review`, `/audit-tests`, `/accept` |
| Tests only | `/audit-tests`, `/accept`, and the `/code-review` Standards axis |
| Comments or docs only | `/code-review`, plus `/deslop` when prose changed |
| Nothing (all findings `REJECT` or `FOLLOW-UP`) | None; carry the prior verdicts forward |

Re-run the invalidated gates in loop order. Never re-run only the gate that failed: a fix can break a gate that already passed.

## 6. Keep Review Independence

- Reviewers stay read-only; they never fix what they found.
- The fixer is a fresh context that has not seen the review conversation.
- The re-reviewer is another fresh context, never the fixer. If the same reviewer is reused, give it only the diff and the finding IDs, not its earlier prose.

## 7. Cap the Loop and Escalate

Track one budget per gate: **two remediation rounds**.

- Round 1: fix, re-prove, re-gate.
- Round 2: fix again with the new evidence.
- A third failure on the same finding or the same gate verdict: stop patching. Run `/diagnosing-bugs` on the premise behind the finding, or escalate to the user with the register and the loop ledger.

Fail closed: an unresolved blocker, or a cap that was hit, ends as `BLOCKED`. Do not weaken a finish condition, delete or skip a check, or narrow the acceptance surface to exit the loop.

## Output Format

1. **Verdict**: `CLEAR`, `CLEAR WITH FOLLOW-UPS`, `BLOCKED`, or `NEEDS HUMAN`.
2. **Finding Register**: ID | Source | Finding | Disposition | Change (`file:line`) | Proof | Status.
3. **Invalidation Ledger**: `F0` to `F1`, gates marked `STALE`, the minimal re-run set, and the result of each re-run.
4. **Loop Ledger**: Round | Gate | Finding | Attempt | Outcome, plus the current budget state per gate.
5. **Decisions Waiting on You**: each `REJECT`, each `FOLLOW-UP`, and any escalated premise, with recommendation, impact, evidence, and risk.

Hard rules: never mark a finding fixed without re-running its own check; never reuse a verdict from a different fingerprint; never report success with an `OPEN` blocker.
