---
name: audit-tests
description: "Audit test completeness, blast radius, and benchmark validity against a diff."
disable-model-invocation: true
---

# Audit Tests

Verify that the diff's test and verification evidence proves real behavior rather than passing by construction.

## Scope and Independence

1. Pin the diff against a base branch or commit (default `main`: `git diff main...HEAD`). Confirm the ref resolves and the diff is non-empty.
2. Read-only audit: inspect code, run existing checks, and run small read-only verification scripts in scratch space, without editing production code.
3. If running inside the same session that wrote the implementation, spawn a read-only subagent with a **fresh context window** to perform this audit so implementation assumptions do not leak into the review.

## Audit Dimensions

### 1. Surface Match

Map every changed behavior to its real verification surface. Compilations, typechecks, and green unit tests are necessary signals, never sufficient proof on their own.

- **CLI**: real command executed against realistic input, verifying stdout, stderr, and exit code.
- **UI**: changed user flow exercised in the running application, verifying interactive and visual states.
- **Storage, migrations, or parsers**: real input replayed and written state read back to verify side effects.
- **Bug fixes**: failing reproduction observed before the fix and passing run observed after the fix.

Mark any check that ran only on a substitute surface or was never executed as `INCONCLUSIVE`, never as passed.

### 2. Test Effectiveness

Judge each added or modified test against two counterfactual edits:

1. **Break the behavior**: introduce a wrong return value, skip a side effect, double a write, or drop a validation check. Flag tests that would still pass due to:
   - Loose or partial assertions.
   - Tautological assertions (recomputing expected values using the same logic as the code under test, or asserting on test-built fixtures).
   - Excessive mocking that tests the mock configuration instead of real behavior.
   - Unpaired negative assertions ("this never happens" without a paired case proving the check fires when the condition holds).
2. **Change the internals**: refactor private helpers, internal call order, or intermediate structures while keeping public seam behavior identical. Flag tests coupled to implementation details that would break during a safe refactor.

Never recommend brittle, mock-heavy tests just to raise coverage. When an automated test would require expensive harness churn for a small boundary, specify the closest cheap executable check instead.

### 3. Blast Radius and Evidence Ladder

Look beyond symbol grep callers to trace indirect coupling:

- API or JSON wire contracts, database columns, and legacy stored data.
- Lifecycle and teardown order (microtasks, unmounts, cleanup hooks, connection pools).
- Pinned library behavior and version quirks (read dependency source if uncertain).
- Feature flags, environment variables, and consumers two to three hops downstream.

Identify the **one or two core facts** that make this change safe. Grade each fact on the five-rung evidence ladder and advance it to rung 4 wherever cheap:

1. **L1 (Claimed)**: asserted without code citation. Invalid on its own.
2. **L2 (Cited)**: backed by a concrete `file:line` in project or dependency source.
3. **L3 (Traced)**: failure path walked step by step and shown unreachable.
4. **L4 (Executed)**: verified by running real code or a minimal script that fails loudly if the assumption is false.
5. **L5 (Live Repro)**: verified end to end in the running application.

Mark any core safety fact you cannot verify with execution as `UNPROVEN`.

### 4. Specialized Blind Spots (Conditional)

Trigger these checks when the diff touches matching territory:

- **Concurrency, retries, locks, state machines, idempotency, or parsers**: sample unit tests miss interleavings and out-of-order events. Flag missing boundary enumeration, property-based tests, fuzz inputs, or invariant checks.
- **Performance claims**: any speedup or non-regression claim must pass all seven benchmark checks:
  1. Name the true bottleneck (limiter) from profiling, and explain why the gain is not larger.
  2. Run every side with production configuration (release build, realistic cache warmth, pool settings).
  3. Check arithmetic against physical limits (disk/network bandwidth, core count, Amdahl share).
  4. Count errors and verify output correctness (fast rejections are invalid wins).
  5. Repeat across at least 5 alternating runs (A, B, A, B) and report median and range.
  6. Measure impact on the end-to-end user path, not only a micro-benchmark.
  7. Confirm the timed work actually executed inside the measured window (no skipped lazy evaluation).

If any of checks 2, 4, or 7 is missing, mark the performance verdict `INCONCLUSIVE`.

### 5. Verification Leverage

Flag manual checks or one-off commands used during development that should be captured as repeatable tests, CI guardrails, scripts, or a project verification guide (via `/setup-verify`).

## Output Format

1. **Verdict**: `PASS`, `PASS WITH GAPS`, `INCONCLUSIVE`, or `INSUFFICIENT`.
2. **Surface Coverage Table**: Changed Behavior | Current Verification | Required Real Surface | Status (`PROVEN` / `MISMATCH` / `UNEXECUTED`).
3. **Core Safety Facts**: each premise, its current evidence rung (`L1` to `L5` or `UNPROVEN`), and exact `file:line` or command output.
4. **Test Gaps (Prioritized)**: split into **Must Fix Before Merge** and **Follow-Up Leverage**. For each gap, state what real bug could slip through and the cheapest test or check that catches it.
5. **Recommended Next Step**: name the exact next slash command matching `Verdict` and the `Handoff Contract` (`/remediate` if any `Must Fix Before Merge`, `INCONCLUSIVE`, or `INSUFFICIENT`; `/accept` if `PASS`; plus `/setup-verify` when `Follow-Up Leverage` flags repeatable manual checks) and provide one paste-ready prompt citing the concrete gap IDs or premises from this report.

Hard rule: never mark an unexecuted command as passed, and cite only observed files, lines, and command outputs.

## Handoff Contract

- **Consumes**: cleaned diff (`git diff <base>...HEAD`), originating requirement or spec, and `Watch-outs Before Editing` from `/how-why` if present.
- **Produces**: `Verdict` (`PASS` / `PASS WITH GAPS` / `INCONCLUSIVE` / `INSUFFICIENT`), `Surface Coverage Table`, `Core Safety Facts`, and `Test Gaps` (`Must Fix Before Merge` + `Follow-Up Leverage`).
- **Next**:
  - `PASS` (or `PASS WITH GAPS` with zero Must-Fix items) -> `/accept`.
  - `PASS WITH GAPS` (with `Must Fix Before Merge`), `INCONCLUSIVE`, or `INSUFFICIENT` -> `/remediate`, then re-run invalidated gates.
  - `Follow-Up Leverage` naming repeatable manual checks or guardrails -> `/setup-verify` or `/retro` (`matt`).
