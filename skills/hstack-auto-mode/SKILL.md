---
name: hstack-auto-mode
description: "Autonomous recipe orchestrator: lock finish condition, build, gate with remediation loops, and report."
disable-model-invocation: true
---

# hstack Auto Mode

Autonomous end-to-end orchestrator. Lock a checkable finish condition, run the matching named recipe across `hstack` and `mattpocock/skills` (with built-in fallbacks), enforce verification gates with bounded remediation back-edges, pause only on hard stops, and deliver an auditable briefing.

## 1. Lock the Finish Condition

Before touching any file, restate:

- The goal and smallest sound scope.
- Concrete, executable pass/fail checks that define done (command outputs, persisted readback, or live UI behavior).

If the prompt gives no checkable outcome and none can be inferred safely from the repo or spec, ask one short clarifying question before starting. Otherwise start immediately.

## 2. Select & Run a Named Recipe Autonomously

Match one recipe, copy its stages into your checklist, and proceed across all reversible steps without pausing at a routine Plan Gate:

| Recipe | Stages Executed |
| :--- | :--- |
| `Tiny Change` | Build -> Clean (light) -> Review (quick) -> Targeted Live/Command Check -> Wrap Up |
| `Investigation` | Understand (`how-why`) -> Wrap Up (strictly read-only) |
| `Bug Fix` | Understand (if unfamiliar) -> Repro & Root Cause (`diagnosing-bugs` fallback) -> Fix + Regression Test -> Clean -> Review -> Audit -> Accept -> Wrap Up -> Evolve Check |
| `Feature` | Understand (`how-why`) -> Inline/Doc Alignment + Prototype Technical Forks -> Build (`tdd` vertical slices; `to-spec` + `to-tickets` if multi-step) -> Clean -> Review -> Audit -> Accept -> Wrap Up -> Evolve Check |
| `Refactoring` | Understand -> Pin behavior -> Subtract dead weight -> Incremental units + parity checks -> Clean -> Review -> Audit -> Accept -> Wrap Up -> Evolve Check |
| `Performance` | Understand -> Profile limiter + baseline -> Optimize -> Clean -> Review -> Audit (7-point benchmark check) -> Accept (E2E check) -> Wrap Up -> Evolve Check |
| `Docs / Verify Setup` | Docs: Understand (verify real paths) -> `technical-writing` -> Clean (prose) -> Verify links/commands -> Wrap Up. Harness: `setup-verify` (proven E2E) -> Wrap Up |

Settle open technical forks with quick throwaway experiments in scratch space instead of asking the user. For multi-step or long runs, maintain a compact **Decision Trail** (`Phase | Decision | Why | Evidence Pointer | Result`).

## 3. Skill Resolution & Standalone Fallbacks

Never call the `Skill` tool on user-invoked skills. Resolve each step's `SKILL.md` on disk (`../<name>/SKILL.md`, `.agents/skills/<name>/SKILL.md`, `~/.claude/skills/<name>/SKILL.md`, `~/.agents/skills/<name>/SKILL.md`) and follow its full checklist and `Handoff Contract`.

Keep one **Accepted Requirement** for review and acceptance: the linked issue, repository spec, or requirement file. When a user clarification changes behavior or non-goals, write it into that record before the gate. Pass that same source pointer, not a condensed paraphrase, to both the review and accept subagents.

Run independent read-only stages (`how-why`, `deslop` Phase 1, `code-review`, `audit-tests`, `accept`, and `wrap-up` Attention) in subagents with a **fresh context window**, passing the resolved `SKILL.md` path, diff/spec pointers, and `Watch-outs Before Editing`.

During Build, drive `tdd` vertical slices directly rather than invoking `implement` or `implement-spec`'s bundled `code-review` and PR-ready tail, preserving clean `Build -> Clean -> Review -> Audit -> Accept` sequencing without duplicate reviews or premature PR-ready flips. If resuming after `implement` already ran, execute `deslop` and apply its post-`implement` rule (skip to `Audit` for comment/prose/dead-code cleanup only; run delta `code-review <pre-deslop-sha>` if structural or suppression fixes ran).

When a paired skill (`mattpocock/skills`) is missing locally, use its inline fallback:

| Missing Skill | Inline Fallback Behavior |
| :--- | :--- |
| `grill-with-docs` | Align goal, invariants, data shapes, and edge cases from repo/spec; update `GLOSSARY.md` or ADRs if present. |
| `diagnosing-bugs` | Capture failing-before repro on real surface, binary-search with runtime evidence, and test shared premise directly after 2 failed fixes. |
| `tdd` / `implement` | Implement in vertical red-green behavioral slices behind the public seam. |
| `code-review` | Fresh-context read-only subagent reviewing `git diff <base>...HEAD` across **Standards** and **Spec** (including `Watch-outs Before Editing`). |
| `pr` | Draft a <1-minute PR body with `technical-writing` clarity rules and `accept`'s `PR Evidence Block` (do not push or open PR without pre-authorization). |
| `retro` | Include concrete `reflect` Track 1 / Track 2 proposals in the closing Evolve Trigger. |

## 4. Non-Negotiable Gates & Remediation Back-Edge

Autonomy never skips verification. Run the recipe's required gates in order:

`Clean` (`deslop`) -> `Review` (`code-review` or fallback) -> `Audit` (`audit-tests`) -> `Accept` (`accept`)

If any gate fails (`Review` finds defects, `Audit` returns `INSUFFICIENT` / `UNPROVEN` core premise / Must-Fix gaps, `Accept` returns `FAIL` or locally fixable `BLOCKED`, or pre-delivery `Attention` spots a critical risk):

1. Invoke `remediate` (`../remediate/SKILL.md`), fix root causes without weakening criteria, and compute the **Evidence Invalidation Matrix**.
2. Re-run automatically from the **earliest invalidated gate** (delta `Review` on `<pre-remediate-sha>` -> `Audit` after localized product fixes, skipping full `Clean` and full base re-review; scoped `Clean` -> delta `Review` after broad product rewrites; `Audit` after test-only edits; `Accept` after env-only fixes). Decline subjective-only review smells rather than looping, and never reuse stale gate verdicts after edits.
3. If `Accept` or `Audit` finds `verify-<app>` drift, run `setup-verify` (Maintain Mode) and re-run `Accept`.
4. **Loop Guard (max 2 rounds)**: stop patching after 2 failed remediation rounds on the same gate or finding class, execute a direct Premise Attack test, and if still failing or blocked, trigger the Escape Hatch below.

## 5. Safety Rails, Escape Hatch & Resume State

- **Never relax the finish condition**: do not weaken assertions, skip gates, or redefine failure as success.
- **Fail closed**: mark unverified checks `INCONCLUSIVE` and unreachable paths `BLOCKED`.
- **Pause only for hard stops**: stop before irreversible external actions unless explicitly pre-authorized in the prompt (pushing shared branches, force-pushing, opening/merging PRs, deploying, destructive data deletion, sending external messages, or missing credentials), or unresolvable product tradeoffs.
- **Dead-end escape hatch**: if two serious remediation attempts fail and the root cause or environment stays blocked, stop cleanly, revert unproductive scratch edits, and report what was tried, what was ruled out, and the exact blocker.
- **Resume State on any stop**: whenever stopping on a hard blocker, irreversible action, or context limit, output a compact **Resume State** block (`Goal & Recipe | Current Stage | Completed Gates & Evidence | Open Findings/Blockers | Next Action`).

## 6. Closing Delivery & Evolve Trigger

Deliver:
1. **Verdict**: `PASS`, `PASS+NOTES`, `FAIL`, or `BLOCKED`.
2. **Plain Summary (<100 words)**: user-facing outcome, bugs caught and fixed along the way, and existing visuals/screenshots.
3. **Decision Trail** (for multi-step runs): compact table of key choices, reasons, evidence pointers, and outcomes.
4. **Live Proof & PR Evidence Block**: exact commands, outputs, or artifact paths ready to paste into `/pr`.
5. **Decisions Waiting on You**: any irreversible step or product call remaining (with recommendation, impact, evidence, and risk).
6. **Attention**: 2 to 4 concrete risk flags from an independent **fresh context window** audit of actual session work and evidence (or `No flags`).
7. **Evolve Trigger (Conditional)**: if any remediation round ran, `Attention` flags are non-empty, `Follow-Up Leverage` or `Uncovered Scope` exists, or `verify-<app>` drifted, end with a ready-to-send `/reflect` (and `/setup-verify` if needed) prompt pre-loaded with those findings.
