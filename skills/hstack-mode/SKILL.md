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

## 2. Match a Playbook

Pick one playbook and write its steps into your working checklist before editing any code:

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
6. Run Verification and Closing Gates below.

### Feature
1. Explore the affected subsystem, `GLOSSARY.md`, and ADRs (via a read-only subagent with a **fresh context window** for broad exploration).
2. Settle the core data shape and public seam first (compare at least two shapes when crossing module boundaries; build a small throwaway prototype in scratch space to settle open technical forks rather than debating in the abstract).
3. **Plan Gate**: present the chosen design, affected files, seam/TDD slice plan, and live acceptance plan; wait for user approval.
4. Build in small vertical TDD slices (one failing behavioral test -> minimal code -> green), keeping internal helpers private behind the seam.
5. Run Verification and Closing Gates below.

### Refactoring
1. Pin current observable behavior with executable checks (tests, snapshots, or recorded command outputs) before moving any code.
2. Subtract dead code, unused adapters, and obsolete compatibility paths before adding structure.
3. **Plan Gate**: present the target boundary, migration sequence, and parity checks; wait for user approval.
4. Restructure in small verifiable units, preserving public seam behavior and verifying parity after each unit.
5. Run Verification and Closing Gates below.

## 3. Human Gates (When to Pause)

- **Plan Gate (default pause)**: pause after designing the change and before editing product code, unless the task is a tiny single-file edit with zero design ambiguity or the user explicitly instructed to skip plan approval.
- **Unresolvable product or UX tradeoffs**: pause when an experiment cannot settle the choice.
- **Irreversible actions**: always pause before pushing shared branches, force-pushing, merging PRs, deploying, running destructive migrations, deleting user data, or breaking external contracts.

## 4. Operating Principles

- **Prove It Works**: check the real running artifact (CLI command, running UI, persisted DB/file readback), never proxies like build success or self-reports.
- **Boundary Discipline and Domain Modeling**: validate and parse untrusted inputs at system boundaries into explicit types or state machines; trust internal types inside.
- **Test Behavior, Not Implementation**: assert public seam outcomes and external side effects; reject tautological or mock-heavy tests.
- **Candor Over Sycophancy**: if an approach or requested scope adds risk without earning its keep, say so plainly with evidence.

## 5. Verification and Closing Gates

Before declaring done, execute all three checks using subagents with **fresh context windows** where possible so author assumptions do not leak into judgment:

1. **Pre-Review Cleanup**: strip dead guards, unused shims, narrating comments, unsafe suppressions (`@ts-ignore`, `eslint-disable`), and AI prose tells; rerun typecheck, lint, and affected tests.
2. **Test Completeness and Blast Radius Audit**: verify surface match, run counterfactual checks on key tests, trace indirect contracts (wire JSON, DB schema, lifecycle, downstream consumers), and verify core safety premises by executing real code (`L4`) rather than verbal claims (`UNPROVEN` if not executed). Apply 7-point benchmark vetting (limiter, prod tuning, physical bounds, error count, >=5 alternating runs, E2E share, work inside timed region) to any perf claim.
3. **Independent Live Acceptance**: verify the running build reflects branch changes (Doctor check), exercise core paths, edge states, persisted side effects, and regressions via real user entry points only (reusing any local `verify-*` guide), clean up only processes you started while keeping proof artifacts, and record `PASS`, `PASS+NOTES`, `FAIL`, or `BLOCKED`.

## 6. Closing Delivery

End with:
1. **Verdict**: `PASS`, `PASS+NOTES`, `FAIL`, or `BLOCKED`.
2. **Plain Summary (<100 words)**: what changed for users, bugs fixed along the way, and visuals/screenshots if produced.
3. **Evidence & PR Snippet**: exact commands, outputs, or artifact paths ready to paste into a PR.
4. **Decisions Waiting on You**: each pending human call with recommendation, user impact, evidence, and risk.
5. **Attention**: 2 to 4 concrete risk flags from an independent fresh-context review of actual session work and evidence (or `No flags` if clean).
