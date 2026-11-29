---
name: hstack-auto-mode
description: "Autonomous end-to-end orchestrator that plans, builds, audits tests, runs live acceptance, and reports."
disable-model-invocation: true
---

# hstack Auto Mode

Autonomous end-to-end orchestrator. Given a goal and checkable finish condition, execute the full engineering loop without stopping at routine planning gates, while enforcing all verification gates and irreversible-action rails.

## 1. Lock the Finish Condition

Before writing code, restate:

- The goal and smallest sound scope.
- Concrete, executable pass/fail checks that define done (real command outputs, persisted state, or live UI behavior).

If the prompt gives no checkable outcome and none can be inferred safely from the repo or spec, ask one short clarifying question before starting. Otherwise begin execution immediately.

Default recipe from the `dev-loop` skill's `recipes/`: `build-and-ship` when a spec exists, `hotfix` for a defect, `review-only` or `audit-only` for a check. A named recipe wins.

## 2. Autonomous Playbook Execution

Select the playbook that matches the work. It tells you how to execute a stage; the recipe decides the order:

- **Investigation (Read-Only)**: trace runtime mechanics (`file:line`) and git/PR history (facts vs inferences vs unknowns); edit nothing.
- **Bug Fix**: reproduce failing-before on the real surface -> binary-search root cause with runtime evidence (if two fixes fail on one premise, test the premise directly) -> apply smallest fix + focused regression test -> verify passing-after on the same surface -> run the gates below.
- **Feature**: trace subsystem, `GLOSSARY.md`, and ADRs (in a read-only subagent with a **fresh context window** for large areas) -> pick data shape and seam -> settle open technical forks by building a quick prototype or experiment instead of asking -> build in small vertical TDD slices -> run the gates below.
- **Refactoring**: pin observable behavior before moving code -> subtract dead code before adding -> restructure in small verifiable units -> prove parity after each unit -> run the gates below.

Proceed autonomously across all reversible work without pausing at a routine Plan Gate. For multi-step or long runs, maintain a concise **Decision Trail** (Phase | Decision | Why | Evidence Pointer | Result) so the user can audit choices quickly.

## 3. Recipes and Gates

Autonomy never skips verification.

### Pick a Runnable Recipe

Read the recipe the user named from the `dev-loop` skill's `recipes/` folder (`../dev-loop/recipes/` from this skill). If none, use `build-and-ship.json` when a spec exists, `hotfix.json` for a defect, and `review-only.json` or `audit-only.json` for a check.

Run only a recipe whose `auto` is `true`. When it is `false`, name the handoff and manual steps it contains and stop: those belong to the user. Never swap in a different recipe without saying so.

### Run the Recipe

1. Check the recipe's `initial` artifacts. If one is missing, stop and name it. Then record the diff fingerprint before the first judging gate, and recompute it after every edit:

`git diff $(git merge-base <base> HEAD)...HEAD | shasum -a 256` (use `sha256sum` on Linux)

2. Evaluate each step's `when`: `always` runs; `if-findings` runs when the register holds OPEN findings; `optional` runs only when the user asked for it or the situation clearly needs it.
3. Every step in a runnable recipe is `inline` per the `dev-loop` skill's `contracts.json` (`../dev-loop/contracts.json` here) and none is `manual`. If a step is not, stop and report the mismatch instead of improvising. Execute an inline step with the playbook (build, diagnosis), the gate catalog (checks), or the Ship section (`/pr`). If `contracts.json` is missing, stop and report an incomplete install; never guess which steps are safe to run.
4. Stop when the recipe's `exit` conditions hold. When a step fails, apply the remediation rules.

### Inline Gate Catalog

Gates 2 to 4 judge the diff, so run each in a **fresh context window** subagent where supported:

1. **Diff Cleanup**: strip impossible-state guards, dead shims, narrating comments, unsafe suppressions, and AI prose tells; rerun typecheck, lint, and affected tests.
2. **Two-Axis Review**: Standards and Spec as parallel fresh-context subagents. Standards findings cite the documented rule; baseline smells stay judgement calls. Spec findings quote the spec line and name what is missing, partial, or wrong. With no spec, mark the axis `UNCOVERED` instead of skipping it silently.
3. **Test Effectiveness and Blast Radius Audit**: verify surface match, check key tests for tautologies or implementation coupling, trace non-grep contracts (wire JSON, DB schema, lifecycle, downstream callers), and verify the 1 to 2 core safety premises by running real code (`L4`). Apply 7-point benchmark vetting to any perf claim. Mark unverified premises `UNPROVEN`.
4. **Independent Live Acceptance**: verify the running artifact matches current branch changes (Doctor check), drive core flows, edge cases, persisted side effects, and adjacent regressions via real user entry points only (reusing any local `verify-*` guide), clean up only processes you started while preserving proof artifacts, and record `PASS`, `PASS+NOTES`, `FAIL`, or `BLOCKED`.

### Ship

When a step reaches `/pr`, write the body from the evidence: Summary, Evidence (Before/After, each tagged with the fingerprint), and Merge Danger (one-way or two-way door, blast radius). A one-way door is a human decision; never approve it for the user.

### When a Gate Fails

Do not patch straight from a gate report. Apply the remediation discipline (the standalone equivalent is `/remediate`):

- One disposition per finding: `FIX`, `FOLLOW-UP` (target and owner), `REJECT` (reason and decision-maker), `EVIDENCE` (add an executable check for an `UNPROVEN` fact, or delete the claim), or `AMEND SPEC` / `REDESIGN` when the spec or the shape is what is wrong. No silent drops, no severity downgrades.
- Dispatch fixes to a fresh-context subagent that sees only the findings, the diff base, and the relevant standards. Re-prove each fix by re-running the check that produced the finding. A changed file is not proof.
- Recompute the fingerprint after the last edit. Verdicts from the previous fingerprint are `STALE`: production-code edits void all four gates, spec or design edits void gates 2 to 4, test-only edits void gates 2 to 4, comment or doc edits void gates 1 and 2. Re-run every voided gate, never only the failed one.

Budget two remediation rounds per gate. A third failure on the same finding triggers the dead-end escape hatch in section 4, never another patch.

## 4. Safety Rails and Escape Hatch

- **Never relax the finish condition**: do not weaken assertions, skip checks, or redefine failure as success.
- **Fail closed**: report unverified checks as `INCONCLUSIVE`, unreachable paths as `BLOCKED`, and never carry a gate verdict across a fingerprint change.
- **Pause only for hard stops**: stop before irreversible external actions unless explicitly pre-authorized in the prompt (force-pushing shared branches, production deploys, destructive data deletion, sending external messages, or missing credentials), or product tradeoffs no experiment can settle.
- **Dead-end escape hatch**: if two or more serious attempts fail and the root cause or environment remains blocked, stop cleanly, revert unproductive scratch edits, and report what was tried, what was ruled out, and the exact blocker.

## 5. Closing Delivery

Deliver:
1. **Verdict**: `PASS`, `PASS+NOTES`, `FAIL`, or `BLOCKED`.
2. **Plain Summary (<100 words)**: user-facing outcome, bugs caught and fixed along the way, and visuals/screenshots if produced.
3. **Decision Trail** (for multi-step runs): compact table of key forks, reasons, evidence pointers, and outcomes.
4. **Live Proof & PR Evidence Block**: exact commands, outputs, or artifact paths ready to paste into a PR, each tagged with the diff fingerprint it was produced on.
5. **Decisions Waiting on You**: any irreversible step or product call remaining (with recommendation, impact, evidence, and risk).
6. **Attention**: 2 to 4 concrete risk flags from an independent fresh-context audit of actual session work and evidence (or `No flags`).
