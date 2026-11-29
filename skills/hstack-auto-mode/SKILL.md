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

## 2. Autonomous Playbook Execution

Select the matching playbook (Investigation, Bug Fix, Feature, or Refactoring) and put its steps into your checklist:

- **Investigation (Read-Only)**: trace runtime mechanics (`file:line`) and git/PR history (facts vs inferences vs unknowns); edit nothing.
- **Bug Fix**: reproduce failing-before on the real surface -> binary-search root cause with runtime evidence (if two fixes fail on one premise, test the premise directly) -> apply smallest fix + focused regression test -> verify passing-after on the same surface -> run Verification Gates.
- **Feature**: trace subsystem, `GLOSSARY.md`, and ADRs (in a read-only subagent with a **fresh context window** for large areas) -> pick data shape and seam -> settle open technical forks by building a quick prototype or experiment instead of asking -> build in small vertical TDD slices -> run Verification Gates.
- **Refactoring**: pin observable behavior before moving code -> subtract dead code before adding -> restructure in small verifiable units -> prove parity after each unit -> run Verification Gates.

Proceed autonomously across all reversible work without pausing at a routine Plan Gate. For multi-step or long runs, maintain a concise **Decision Trail** (Phase | Decision | Why | Evidence Pointer | Result) so the user can audit choices quickly.

## 3. Non-Negotiable Verification Gates

Autonomy never skips verification. Before reporting completion, run all three checks using **fresh context window** subagents where supported:

1. **Diff Cleanup**: strip impossible-state guards, dead shims, narrating comments, unsafe suppressions, and AI prose tells; rerun typecheck, lint, and affected tests.
2. **Test Effectiveness and Blast Radius Audit**: verify surface match, check key tests for tautologies or implementation coupling, trace non-grep contracts (wire JSON, DB schema, lifecycle, downstream callers), and verify the 1 to 2 core safety premises by running real code (`L4`). Apply 7-point benchmark vetting to any perf claim. Mark unverified premises `UNPROVEN`.
3. **Independent Live Acceptance**: verify the running artifact matches current branch changes (Doctor check), drive core flows, edge cases, persisted side effects, and adjacent regressions via real user entry points only (reusing any local `verify-*` guide), clean up only processes you started while preserving proof artifacts, and record `PASS`, `PASS+NOTES`, `FAIL`, or `BLOCKED`.

## 4. Safety Rails and Escape Hatch

- **Never relax the finish condition**: do not weaken assertions, skip checks, or redefine failure as success.
- **Fail closed**: report unverified checks as `INCONCLUSIVE` and unreachable paths as `BLOCKED`.
- **Pause only for hard stops**: stop before irreversible external actions unless explicitly pre-authorized in the prompt (force-pushing shared branches, production deploys, destructive data deletion, sending external messages, or missing credentials), or product tradeoffs no experiment can settle.
- **Dead-end escape hatch**: if two or more serious attempts fail and the root cause or environment remains blocked, stop cleanly, revert unproductive scratch edits, and report what was tried, what was ruled out, and the exact blocker.

## 5. Closing Delivery

Deliver:
1. **Verdict**: `PASS`, `PASS+NOTES`, `FAIL`, or `BLOCKED`.
2. **Plain Summary (<100 words)**: user-facing outcome, bugs caught and fixed along the way, and visuals/screenshots if produced.
3. **Decision Trail** (for multi-step runs): compact table of key forks, reasons, evidence pointers, and outcomes.
4. **Live Proof & PR Evidence Block**: exact commands, outputs, or artifact paths ready to paste into a PR.
5. **Decisions Waiting on You**: any irreversible step or product call remaining (with recommendation, impact, evidence, and risk).
6. **Attention**: 2 to 4 concrete risk flags from an independent fresh-context audit of actual session work and evidence (or `No flags`).
