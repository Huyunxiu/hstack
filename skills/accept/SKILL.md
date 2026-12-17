---
name: accept
description: "Run independent end-to-end live acceptance testing against the real running artifact."
disable-model-invocation: true
---

# Accept

Exercise the modified application as an independent end user and produce verifiable acceptance evidence before shipping.

## Non-Negotiable Rules

1. **Independent verifier**: if running inside the implementation session, spawn a subagent with a **fresh context window** to execute acceptance so author assumptions do not bias checks.
2. **Never edit product code**: acceptance records findings and does not modify application logic, relax acceptance criteria, or patch around missing prerequisites.
3. **Unit tests and green CI are not acceptance**: drive the live artifact through real user entry points (UI, CLI, HTTP/API, or public library boundary). Never use internal setters or test-only backdoors.
4. **Finish the checklist before a verdict**: every checklist row has either captured proof or a recorded attempt. An unattempted row is `INCONCLUSIVE` with the remaining action, not `BLOCKED`. Use `BLOCKED` only when a live attempt stops at a named environment or prerequisite. Continue local work; if you must end early, return the partial matrix and remaining checklist with no terminal verdict.
5. **A probe must be able to fail**: for every live check, name the observation that would differ if the behavior were absent. If the pass and the fail look identical (for example, counting log lines that a retry window suppresses either way), mark the item `INCONCLUSIVE` in the matrix and name it under `Uncovered Scope`.

## Steps

### 1. Build a User-POV Acceptance Checklist

- Read the **Accepted Requirement** from its durable source: the linked issue, repository spec, or requirement file. Chat messages and condensed prompts are not requirement sources. If a user clarification changes behavior or non-goals, the record must include it before review and acceptance start; if it is missing or conflicts with the clarification, report that requirement gap and do not guess.
- If the repository has a local verification guide (such as `.agents/skills/verify-*/SKILL.md`, `.claude/skills/verify-*/SKILL.md`, `.cursor/skills/verify-*/SKILL.md`, or `docs/verify-*.md`), follow its Launch, Doctor, Drive, Evidence, and Cleanup instructions first.
- Cover four categories in the checklist:
  1. **Core happy paths**: how a user triggers the feature, visible feedback, and final outcome.
  2. **Error and edge states**: invalid input, empty states, failure messages, retries or cancellations, and missing prerequisites.
  3. **Persisted side effects**: files written, database rows updated, outbound requests, exit codes, and logs read back from storage.
  4. **Adjacent regressions and UX polish**: nearby existing flows still work, and error messages tell users what to do.

### 2. Launch and Run a Doctor Check

- Build or start the modified artifact using the project's real dev or production entry command.
- Run a read-only **Doctor** check before testing: verify the running process, port, binary, or build output actually reflects the current branch's changes (not a stale server or cached build) and that seed data, auth, and dependencies are ready for real use.

### 3. Drive Every Item and Capture Proof

- Exercise each checklist item through its real user surface.
- Capture both the action and the resulting state plus side effects: exact commands, verbatim key outputs, read-back values, response bodies, logs, or screenshot paths.
- When testing a `--dry-run` or safe mode, verify by observation (files, git refs, network/logs) that no unintended side effect occurred.
- Start each checklist row. A row is complete only when it has captured proof or a recorded attempt. If an attempted path stops at a missing environment, credential, entitlement, or external dependency, record the exact blocker and attempted route, then mark it `BLOCKED`. If the run ends before a row starts, mark it `INCONCLUSIVE`, name the remaining action, and keep it out of a terminal verdict.
- Never weaken the journey to force a pass.

### 4. Clean Up and Confirm Evidence Survives

- Stop only processes, temporary files, and scratch data started during this acceptance run. Never kill unrelated processes by generic name.
- After cleanup, verify that every saved screenshot, log, or transcript artifact referenced in the report still exists at its stated path.

## Output Format

1. **Acceptance Verdict** (choose one only after every checklist row has captured proof or a recorded attempt):
   - `PASS`: every checklist row ran live and passed with captured proof.
   - `PASS+NOTES`: every checklist row was attempted; all core behavior passed live; minor non-blocking UX or operational notes remain.
   - `FAIL`: a real defect or unmet requirement was observed.
   - `BLOCKED`: core paths could not run live after an attempted route stopped at a named environment or prerequisite blocker.

   If any checklist row did not start, omit a terminal verdict. Return the partial `Acceptance Matrix` and a **Remaining Checklist** (item, missing action, known blocker, if any). Do not relabel an unattempted row `BLOCKED`.
2. **Acceptance Matrix**: Item | Category | Status (`PASS` / `FAIL` / `BLOCKED` / `INCONCLUSIVE`) | Action & Captured Proof. Use `INCONCLUSIVE` for an unattempted row or for a probe that cannot distinguish pass from fail.
3. **Findings** (if any, ordered `Blocker` then `Minor`): expected behavior, actual behavior, minimal reproduction steps, and raw error/output evidence.
4. **Uncovered Scope**: state honestly what this run did not cover and why, including any observed drift or missing coverage in local `verify-<app>` guides. An `INCONCLUSIVE` item belongs here too: either it did not start and names the remaining action, or it ran but its pass and fail look the same, so it carries no proof.
5. **PR Evidence Block**: a concise Before / After (or live command output) snippet ready to paste into `/pr`.
6. **Recommended Next Step**: name the exact next slash command matching the result (`/pr` + `/wrap-up` on `PASS` or `PASS+NOTES`, `/remediate` on `FAIL` or local `BLOCKED`, `/setup-verify` on `verify-<app>` drift, `/accept` with the Remaining Checklist after an incomplete run, or `/wrap-up` on external `BLOCKED`) and provide one paste-ready prompt referencing the concrete findings, remaining checklist, or `PR Evidence Block`.

## Handoff Contract

- **Consumes**: Accepted Requirement from its durable source (linked issue, repository spec, or requirement file), `git diff <base>...HEAD`, local `verify-<app>` guide (if present), and `Surface Coverage Table` from `/audit-tests`.
- **Produces**: `Acceptance Verdict` (`PASS` / `PASS+NOTES` / `FAIL` / `BLOCKED`) when every checklist row has proof or a recorded attempt, or `Remaining Checklist` for an incomplete run; plus `Acceptance Matrix`, `Findings`, `Uncovered Scope` (including any `verify-<app>` drift), and `PR Evidence Block`.
- **Next**:
  - Incomplete run with a `Remaining Checklist` -> continue `/accept` from the unattempted rows, then issue the verdict.
  - `PASS` or `PASS+NOTES` -> `/pr` (reuse `PR Evidence Block`) and `/wrap-up`.
  - `FAIL` -> `/remediate`, then re-run invalidated gates.
  - `BLOCKED` -> fix local prerequisites via `/remediate` or escalate missing external prerequisites via `/wrap-up`.
  - Stale or missing `verify-<app>` guide -> `/setup-verify` (Maintain or Create Mode), then re-run `/accept`.
