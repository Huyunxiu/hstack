---
name: hstack-mode
description: "Human-gated orchestrator that selects a playbook, confirms the plan, then builds and verifies."
disable-model-invocation: true
---

# hstack Mode

Human-gated end-to-end orchestrator. You plan, confirm with the user at the Plan Gate, then drive implementation, diff cleanup, test auditing, live acceptance, and a plain closing briefing.

## 1. Frame the Goal

Restate in 2 to 4 plain sentences:

- The user's goal.
- The smallest sound change that satisfies it.
- The explicit, checkable finish condition (pass or fail on real behavior, never "it compiles").

Naming a recipe (`/hstack-mode hotfix`) makes it the plan; otherwise use `full-loop`.

## 2. Match a Playbook

Pick the playbook that matches the work. A playbook tells you how to execute a stage; the recipe decides the order:

### Investigation (Read-Only)
1. Trace runtime mechanics from code (entry points, data/control flow, state owners, `file:line`).
2. Check git/PR history (`git log`, `git blame`, ADRs, `GLOSSARY.md`) and separate recorded facts, explicit inferences, and unknowns.
3. Return findings, evidence used, and a tradeoffs table. Edit no product files.

### Bug Fix
1. Reproduce the failure on the real matching surface first (capture the failing-before output).
2. Binary-search hypotheses with runtime evidence (logs, traces, minimal scripts). If two fixes fail on the same premise, write that premise down and test it directly before writing a third fix.
3. **Plan Gate**: present the confirmed root cause, smallest fix, regression test seam, and live verification plan; wait for user approval.
4. Implement the smallest root-cause fix plus a focused behavioral regression test (or closest executable check if a unit test requires brittle harness churn).
5. Verify the original reproduction now passes on the same real surface.
6. Run the gates below.

### Feature
1. Explore the affected subsystem, `GLOSSARY.md`, and ADRs (via a read-only subagent with a **fresh context window** for broad exploration).
2. Settle the core data shape and public seam first (compare at least two shapes when crossing module boundaries; build a small throwaway prototype in scratch space to settle open technical forks rather than debating in the abstract).
3. **Plan Gate**: present the chosen design, affected files, seam/TDD slice plan, and live acceptance plan; wait for user approval.
4. Build in small vertical TDD slices (one failing behavioral test -> minimal code -> green), keeping internal helpers private behind the seam.
5. Run the gates below.

### Refactoring
1. Pin current observable behavior with executable checks (tests, snapshots, or recorded command outputs) before moving any code.
2. Subtract dead code, unused adapters, and obsolete compatibility paths before adding structure.
3. **Plan Gate**: present the target boundary, migration sequence, and parity checks; wait for user approval.
4. Restructure in small verifiable units, preserving public seam behavior and verifying parity after each unit.
5. Run the gates below.

## 3. Human Gates (When to Pause)

- **Plan Gate (default pause)**: pause after designing the change and before editing product code, unless the task is a tiny single-file edit with zero design ambiguity or the user explicitly instructed to skip plan approval.
- **Unresolvable product or UX tradeoffs**: pause when an experiment cannot settle the choice.
- **Irreversible actions**: always pause before pushing shared branches, force-pushing, merging PRs, deploying, running destructive migrations, deleting user data, or breaking external contracts.
- **Remediation cap**: when the same finding fails two remediation rounds, stop patching and bring the register and loop ledger to the user.

## 4. Operating Principles

- **Prove It Works**: check the real running artifact (CLI command, running UI, persisted DB/file readback), never proxies like build success or self-reports.
- **Boundary Discipline and Domain Modeling**: validate and parse untrusted inputs at system boundaries into explicit types or state machines; trust internal types inside.
- **Test Behavior, Not Implementation**: assert public seam outcomes and external side effects; reject tautological or mock-heavy tests.
- **Candor Over Sycophancy**: if an approach or requested scope adds risk without earning its keep, say so plainly with evidence.

## 5. Recipes and Gates

The order is a recipe, not a rule. Read the recipe the user named from the `dev-loop` skill's `recipes/` folder (default `full-loop.json`; from this skill that is `../dev-loop/recipes/`) and run its steps in order.

### Run the Recipe

1. Check the recipe's `initial` artifacts. If one is missing, stop and name it. Then record the diff fingerprint before the first judging gate, and recompute it after every edit:

`git diff $(git merge-base <base> HEAD)...HEAD | shasum -a 256` (use `sha256sum` on Linux)

2. Evaluate each step's `when`: `always` runs; `if-findings` runs when the register holds OPEN findings; `optional` runs only when the user asked for it or the situation clearly needs it.
3. Read the step skill's `orchestrator` field in the `dev-loop` skill's `contracts.json` (`../dev-loop/contracts.json` from this skill):
   - `inline`: do the work yourself: the playbook for build and diagnosis steps, the gate catalog for check steps, the Ship section for `/pr`.
   - `handoff`: give the user the exact command and wait. Never report a handoff step as done.

If `contracts.json` is missing because the orchestrator was installed without `dev-loop`, treat every step as `handoff` except the gates below, and say so.

4. Stop when the recipe's `exit` conditions hold. When a step fails, apply the remediation rules.
5. A step with `manual` instead of `skill` is a human gate (`merge`, `postmerge`). Present it, wait, and never report it done.

Do not add steps the recipe does not name, and do not skip an `always` step because it looks redundant.

### Inline Gate Catalog

Gates 2 to 4 judge the diff, so run each in a subagent with a **fresh context window** so author assumptions do not leak into judgment; gate 1 is mechanical and may run inline.

1. **Diff Clean**: strip dead guards, unused shims, narrating comments, unsafe suppressions (`@ts-ignore`, `eslint-disable`), and AI prose tells; rerun typecheck, lint, and affected tests.
2. **Two-Axis Review**: Standards and Spec as parallel fresh-context subagents. Standards findings cite the documented rule; baseline smells stay judgement calls. Spec findings quote the spec line and name what is missing, partial, or wrong. If no spec exists, mark the axis `UNCOVERED` instead of silently skipping it.
3. **Test Completeness and Blast Radius**: verify surface match, run counterfactual checks on key tests, trace indirect contracts (wire JSON, DB schema, lifecycle, downstream consumers), and verify core safety premises by executing real code (`L4`) rather than verbal claims (`UNPROVEN` when not executed). Apply 7-point benchmark vetting (limiter, prod tuning, physical bounds, error count, >=5 alternating runs, E2E share, work inside timed region) to any perf claim.
4. **Independent Live Acceptance**: verify the running build reflects branch changes (Doctor check), exercise core paths, edge states, persisted side effects, and regressions via real user entry points only (reusing any local `verify-*` guide), clean up only processes you started while keeping proof artifacts, and record `PASS`, `PASS+NOTES`, `FAIL`, or `BLOCKED`.

### Ship

When a step reaches `/pr`, write the body from the evidence: Summary, Evidence (Before/After, each tagged with the fingerprint), and Merge Danger (one-way or two-way door, blast radius). A one-way door is a human decision; never approve it for the user.

### When a Gate Fails

Apply the remediation discipline below. The standalone command that runs the same flow for the user is `/remediate`; resume the gates only when its verdict would be `CLEAR` or `CLEAR WITH FOLLOW-UPS`. Three rules are non-negotiable:

- One disposition per finding: `FIX`, `FOLLOW-UP` (target and owner), `REJECT` (reason and decision-maker), `EVIDENCE` (add an executable check for an `UNPROVEN` fact, or delete the claim), or `AMEND SPEC` / `REDESIGN` when the spec or the shape is what is wrong. No silent drops, no severity downgrades.
- Re-prove each fix by re-running the check that produced the finding. A changed file is not proof.
- Recompute the fingerprint after the last edit. Verdicts from the previous fingerprint are `STALE`: production-code edits void all four gates, spec or design edits void gates 2 to 4, test-only edits void gates 2 to 4, comment or doc edits void gates 1 and 2. Re-run every voided gate, never only the failed one. When unsure, re-run from gate 1.

Budget two remediation rounds per gate. A third failure on the same finding stops the patching: diagnose the premise behind it, or bring the register and the loop ledger to the user. Never lower a severity, skip a check, or narrow the acceptance surface to exit the loop.

## 6. Closing Delivery

End with:
1. **Verdict**: `PASS`, `PASS+NOTES`, `FAIL`, or `BLOCKED`.
2. **Plain Summary (<100 words)**: what changed for users, bugs fixed along the way, and visuals/screenshots if produced.
3. **Evidence & PR Snippet**: exact commands, outputs, or artifact paths ready to paste into a PR, each tagged with the diff fingerprint it was produced on.
4. **Decisions Waiting on You**: each pending human call with recommendation, user impact, evidence, and risk.
5. **Attention**: 2 to 4 concrete risk flags from an independent fresh-context review of actual session work and evidence (or `No flags` if clean).
