---
name: deslop
description: "Remove AI-generated code bloat, narrating comments, unsafe suppressions, and prose slop from a diff."
disable-model-invocation: true
---

# Deslop

Strip AI bloat, narrating comments, unsafe lint/type suppressions, and inflated prose from the diff after implementation and before review or test auditing.

## Scope

Use caller-specified files or commit range if provided. Otherwise inspect the current diff against the base branch (default `main`: `git diff main...HEAD`) plus uncommitted working tree changes.

## Phase 1: Independent Audit

Spawn a read-only subagent with a **fresh context window** to inspect the scoped diff (an author defends its own comments and guards; fresh eyes catch them cleanly). Have it report across three categories:

1. **Code Slop**
   - Defensive guards for impossible states or already-validated inputs.
   - Dead compatibility shims, unused parameters, and speculative abstractions not required by the task.
   - Redundant thin wrappers that only forward calls.
   - Unrelated drive-by edits outside the task scope.

2. **Comments and Suppressions**
   Apply a strict keep-list. Only these comments survive:
   - Legal or license headers.
   - Public API doc comments defining a contract.
   - Non-obvious behavior forced by an external dependency, platform, vendor, or protocol we cannot reshape.
   - Issue or RFC links explaining a constraint code cannot express.
   - Style-only formatter ignores (such as `prettier-ignore`).

   Flag everything else for removal: narrating comments ("increment counter"), section banners, commented-out code, apologies, and long justifications.
   - If a comment explains surprising behavior in our *own* code, delete the comment and flag the exact symbol for a small rename, type, or extraction that makes the code self-explanatory.
   - Audit `@ts-ignore`, `@ts-expect-error`, `eslint-disable`, and similar suppressions. If the underlying rule protects correctness or type safety, flag the suppression for deletion and name the root cause to fix.
   - For constraint comments (`do not remove`, `must stay in order`), trace the symbol and git history first.

3. **Prose Slop** (docs, READMEs, PR text, error copy in the diff)
   Flag AI writing patterns:
   - Inflated vocabulary (`delve`, `crucial`, `leverage`, `underscore`, `landscape`, `foster`, `enhance`, `paradigm`, `vibrant`, `testament`).
   - Filler phrases (`in order to`, `it is important to note that`, trailing `-ing` clauses adding no fact).
   - Formulaic structures (`not just X, but Y`, forced triads, bold-label restatements, vague wrap-up sentences).
   - Decorative emojis, over-bolding, and em-dashes used where a period or comma belongs.

## Phase 2: Clean and Fix

1. Remove confirmed code slop, non-keep comments, and prose slop. Never touch files or behaviors outside the scoped diff.
2. Apply minimal root-cause fixes for any our-code surprises or correctness suppressions flagged in Phase 1. Do not add new symptom guards.
3. For real constraint comments (`do not remove`), offer the user the cheapest structural encoding (type check, test, or lint rule). Wait for approval before introducing new guardrails; if approved, encode the check first and delete the comment.
4. Rewrite flagged prose using concrete verbs, mechanisms, and numbers.

## Phase 3: Verify

Run the repository's typecheck, linter, and affected tests after cleanup to prove zero behavior regression.

## Report

Summarize: deleted code slop, comment deletion count by file, kept comments with their keep-list category, refactors and suppression fixes applied, constraint-encoding proposals, and verbatim verification check results. End with **Recommended Next Step**:
- If `/implement` or `/implement-spec` already ran its bundled `code-review` (and any initial hard defects already converged): name `/audit-tests` when cleanup only removed comments, prose slop, or unused dead lines (no behavioral or structural edits), or name a delta `/code-review <pre-deslop-sha>` followed by `/audit-tests` when Phase 2 applied structural refactors or suppression root-cause fixes.
- If the diff has not been reviewed yet (such as after manual `/tdd`, `/diagnosing-bugs`, `/hstack-mode`, or direct edits): name `/code-review <base>`.
- If cleanup was scoped to a broad `/remediate` rewrite (and `/code-review <base>` already ran earlier): name a delta `/code-review <pre-remediate-sha>` (do not re-run full `/code-review <base>`), then advance to `/audit-tests`.
- In all cases, also mention `/retro` (`matt`) if deferred constraint-encoding proposals remain, and provide one paste-ready prompt.

## Handoff Contract

- **Consumes**: scoped diff (`git diff <base>...HEAD` + working tree) and `Watch-outs Before Editing` from `/how-why` if present.
- **Produces**: cleaned diff and `Cleanup Report` (deletions, suppression fixes, constraint-encoding proposals, and verbatim check results).
- **Next**: post-`/implement(-spec)` after CR converges -> `/audit-tests` (if comments, prose, or dead-code cleanup only) or delta `/code-review <pre-deslop-sha>` -> `/audit-tests` (if Phase 2 made structural or suppression fixes); unreviewed diff -> `/code-review <base>`; broad post-`/remediate` rewrite -> delta `/code-review <pre-remediate-sha>` -> `/audit-tests`; carry any deferred constraint-encoding proposals into `/retro` (`matt`).
