# hstack

> 中文版：[README.zh.md](./README.zh.md)

Personal Agent Skills kit built to pair with [`mattpocock/skills`](https://github.com/mattpocock/skills), closing the end-to-end engineering loop from pre-change code archaeology to live acceptance, remediation, and closing briefings.

**Fully self-contained**: all checklists, evidence ladders, and acceptance workflows are inlined in each skill with zero runtime dependency on `pstack`.

## Two Entry Points

| Command | Style | When to Use | Example |
| :--- | :--- | :--- | :--- |
| `/hstack-help` | Step-by-step manual router | You want full control between steps across all 7 recipes and back-edges | `/hstack-help I finished implementing, what next?` |
| `/hstack-mode` | Recipe orchestrator (gated / auto / auto-pr) | You want one prompt to match a recipe, pause at Plan Gate by default, add `auto` for autonomous execution, or add `auto-pr` (for features or bugs) to run all gates up to PR Ready (never auto-merge) | `/hstack-mode add --json output`, `/hstack-mode auto-pr <spec>`, or `/hstack-mode auto-pr fix #214` |

## Closed-Loop Workflow (`mattpocock/skills` + `hstack`)

```text
  ┌────────────────────────── Evolve Feedback Loop ───────────────────────────┐
  ▼                                                                           │
[1. Understand] /how-why (hstack) -> Watch-outs Before Editing                │
  │                                                                           │
  ▼                                                                           │
[2. Align]      /grill-with-docs (matt or fallback) (+ /wayfinder /prototype) │
  │             [Plan Gate in /hstack-mode]                                   │
  ▼                                                                           │
[3. Build & CR] /to-spec -> /to-tickets -> /implement or /implement-spec      │
  │             (includes /tdd + initial /code-review; keep PRs draft)        │
  │             (or /diagnosing-bugs / manual /tdd without built-in CR)       │
  │                                                                           │
  │   ┌─────── Gate / CI / Attention Back-Edge (/remediate, max 2x) ───────┐  │
  ▼   ▼        Delta CR on <pre-remediate-sha>; decline subjective smells  │  │
[4. Clean]      /deslop (hstack, once after CR converges & before Audit) ──┤  │
  │             (unreviewed diff -> /code-review <base>; structural/       │  │
  │              suppression fix -> delta /code-review <pre-deslop-sha>)   │  │
  ▼                                                                        │  │
[5. Audit]      /audit-tests (hstack) ─────────────────────────────────────┤  │
  │               └── Follow-Up Leverage ──┐                               │  │
  ▼                                        ▼                               │  │
[6. Accept]     /accept (hstack) <── /setup-verify (hstack, drift loop) ───┤  │
  │               └── PR Evidence Block                                    │  │
  ▼                                                                        │  │
[7. Ship]       /pr (matt or PR Evidence Block fallback) ──────────────────┤  │
  │                                                                        │  │
  ▼                                                                        │  │
[8. Wrap Up]    /wrap-up (hstack) -> <100w + Decisions + Attention ────────┘  │
  │                                                                           │
  ▼                                                                           │
[9. Evolve]     /retro (matt) ────────────────────────────────────────────────┘
                Turns Attention flags, Uncovered Scope, & Follow-Up Leverage
                into updated skills, lints, types, tests, and verify-<app>
```

**Accepted Requirement**: after a user clarification changes accepted behavior or non-goals, write it into the linked issue or repository spec. `/code-review` and `/accept` use that record as their requirement source, not a chat summary or prompt paraphrase.

**7 Named Recipes**: `Tiny Change`, `Investigation`, `Bug Fix`, `Feature`, `Refactoring`, `Performance`, and `Docs / Verify Setup`. `/hstack-mode` resolves sibling `SKILL.md` files on disk, includes standalone fallbacks when `mattpocock/skills` is not installed, and loads specialized guides on demand from `skills/hstack-mode/recipes/` (`feature`, `bug-fix`, `refactoring`, `performance`, `forensics`, `visual-parity`, `interrogate`, `custom-workflow`) with zero upfront context load.

> **Two build paths, one gate order**: when Stage 3 uses `/implement` or `/implement-spec`, settle any hard initial `/code-review` defects first (max 2 rounds via `/remediate` + delta `/code-review <pre-remediate-sha>`), then run `/deslop` once before `/audit-tests` (comment/prose/dead-code cleanup skips re-review straight to `/audit-tests`). When Stage 3 uses manual `/tdd`, `/diagnosing-bugs`, or `/hstack-mode`, run `/deslop` -> `/code-review <base>` -> `/audit-tests`.

## Skills

Every skill folder contains an authoritative English `SKILL.md` (loaded by agents) and a Chinese translation `SKILL.zh.md` (for human reference). All skills are user-invoked (`disable-model-invocation: true`), adding zero permanent context load and never interfering with `mattpocock/skills` auto-invocation.

| Skill | Stage | Summary | English | Chinese |
| :--- | :--- | :--- | :--- | :--- |
| `/how-why` | Before coding | Read-only walkthrough of how code works and git/PR history of why | [SKILL.md](skills/how-why/SKILL.md) | [SKILL.zh.md](skills/how-why/SKILL.zh.md) |
| `/deslop` | Post-implement / pre-audit | Remove AI code bloat, narrating comments, unsafe suppressions, and prose slop | [SKILL.md](skills/deslop/SKILL.md) | [SKILL.zh.md](skills/deslop/SKILL.zh.md) |
| `/audit-tests` | After review | Audit surface match, counterfactual test effectiveness, blast radius, and benchmarks | [SKILL.md](skills/audit-tests/SKILL.md) | [SKILL.zh.md](skills/audit-tests/SKILL.zh.md) |
| `/accept` | Before PR | Independent live end-to-end acceptance returning verdict and PR Evidence | [SKILL.md](skills/accept/SKILL.md) | [SKILL.zh.md](skills/accept/SKILL.zh.md) |
| `/remediate` | Gate back-edge | Fix findings from gates, CI, or PR reviews at root cause and compute invalidated gates | [SKILL.md](skills/remediate/SKILL.md) | [SKILL.zh.md](skills/remediate/SKILL.zh.md) |
| `/setup-verify` | Repo setup / upkeep | Generate and end-to-end prove a local `verify-<app>` guide and feature map | [SKILL.md](skills/setup-verify/SKILL.md) | [SKILL.zh.md](skills/setup-verify/SKILL.zh.md) |
| `/wrap-up` | Closing | Plain-language summary, decisions waiting on you, and Attention risk audit | [SKILL.md](skills/wrap-up/SKILL.md) | [SKILL.zh.md](skills/wrap-up/SKILL.zh.md) |
| `/hstack-help` | Loop router | Closed-loop router mapping all stages, back-edges, recipes, and fallbacks | [SKILL.md](skills/hstack-help/SKILL.md) | [SKILL.zh.md](skills/hstack-help/SKILL.zh.md) |
| `/hstack-mode` | Orchestrator | Recipe orchestrator with Plan Gate, `auto` / `auto-pr` (to PR Ready), gates, remediation loops, and resume state | [SKILL.md](skills/hstack-mode/SKILL.md) | [SKILL.zh.md](skills/hstack-mode/SKILL.zh.md) |

## Daily Usage (`/hstack-mode`)

Three execution levels: **default** (pause at Plan Gate before editing), **`auto`** (autonomous local run, pause before push/PR), and **`auto-pr`** (autonomous through all gates up to **PR Ready**, never auto-merge).

1. **Feature (align first, then hand off to PR Ready)**
   - Run `/grill-with-docs`, persist the result with `/to-spec` (and `/to-tickets` if large), then `/clear` if context is heavy.
   - Hand off to `/hstack-mode` (skips `Align` and Plan Gate, loads [feature.md](skills/hstack-mode/recipes/feature.md), and drives all gates to PR Ready):
     ```text
     /hstack-mode auto-pr implement docs/spec-json-export.md; keep text output byte-identical
     ```
2. **Bug Fix (direct to PR Ready)**
   - Loads [bug-fix.md](skills/hstack-mode/recipes/bug-fix.md); requires a failing-before reproduction on the real surface first and stops as `BLOCKED` if unreproducible:
     ```text
     /hstack-mode auto-pr fix #214: network timeout retry writes duplicate orders
     ```
3. **Refactoring or risky module (review plan before editing)**
   - Default mode loads [refactoring.md](skills/hstack-mode/recipes/refactoring.md), pins behavior first, and pauses at Plan Gate before modifying product files:
     ```text
     /hstack-mode refactor src/billing/ into a typed state machine without changing external API behavior
     ```
4. **Performance or local-only autonomous run (`auto`)**
   - Loads [performance.md](skills/hstack-mode/recipes/performance.md), freezes a calibrated harness, runs all gates locally, and stops before pushing or opening a PR:
     ```text
     /hstack-mode auto: bring list query P95 under 200ms on the sample dataset with zero errors
     ```
5. **Specialized branches (loaded on demand)**
   - Read-only forensics ([forensics.md](skills/hstack-mode/recipes/forensics.md)): `/hstack-mode diagnose main-thread stall from profile.cpuprofile`
   - High-risk adversarial review ([interrogate.md](skills/hstack-mode/recipes/interrogate.md)): off by default; defaults to 1 focused adversary on your top 1 to 2 risk surfaces (scale to 2 distinct-vendor adversaries only for critical auth, billing, or core state-machine changes). Example: `/hstack-mode auto-pr <spec>; run interrogate targeting tenant isolation and concurrent double-charge`
   - Pixel-exact UI migration ([visual-parity.md](skills/hstack-mode/recipes/visual-parity.md)): `/hstack-mode auto-pr migrate Button to the new design system with zero visual-parity diff`
   - Custom / large cross-cutting workflow ([custom-workflow.md](skills/hstack-mode/recipes/custom-workflow.md)): `/hstack-mode migrate legacy auth + session store in phases with baseline harness first`

**Three habits that save rework**:
- State a checkable finish condition (observed behavior or command output) instead of hand-writing steps.
- Paste the emitted `Resume State` block into a fresh session to continue after any blocker or pause.
- Use `/hstack-help` whenever you prefer driving steps manually (`/grill-with-docs -> /implement(-spec) -> /deslop -> /audit-tests -> /accept -> /pr`).

## Installation and Updates

### Option 1: `npx skills` (Recommended for most agents)

```bash
# Interactive install of all or selected skills
npx skills@latest add Huyunxiu/hstack

# Install to a specific agent (claude-code, codex, cursor, etc.)
npx skills@latest add Huyunxiu/hstack -a claude-code

# Install specific skills only
npx skills@latest add Huyunxiu/hstack --skill audit-tests --skill accept

# Update installed skills
npx skills@latest update
```

### Option 2: Plugin Marketplace (Claude Code & Codex)

**Claude Code**

```bash
claude plugin marketplace add Huyunxiu/hstack
claude plugin install hstack@hstack
```

**Codex**

```bash
codex plugin marketplace add Huyunxiu/hstack
codex plugin add hstack@hstack
```

### Option 3: Local Editable Symlinks (`link-skills.sh`)

Clone this repository and link all skills into `~/.claude/skills` and `~/.agents/skills`, or pass `--dest` (repeatable) to target custom directories:

```bash
# Preview symlinks without touching disk
./scripts/link-skills.sh --dry-run

# Create symlinks in default directories (skips and warns on collisions; pass --force to overwrite)
./scripts/link-skills.sh

# Link into one or more custom directories instead of the defaults
./scripts/link-skills.sh --dest ~/.cursor/skills
./scripts/link-skills.sh --dest ~/.cursor/skills --dest /path/to/project/.agents/skills

# Remove only symlinks pointing into this repository (works with --dest too)
./scripts/link-skills.sh --unlink
./scripts/link-skills.sh --dest ~/.cursor/skills --unlink
```

Because entries are symlinks, pulling or editing this repo takes effect immediately. Re-run `./scripts/link-skills.sh` after adding or renaming a skill.

## Quick Copy-Paste Prompts

When you prefer pasting a prompt directly instead of typing a slash command:

### 1. Test Completeness Audit (`/audit-tests`)

```text
Audit test completeness on git diff main...HEAD from an independent perspective (do not edit product code):
1. Surface match: verify each changed behavior on its real artifact surface (not build logs or unit tests alone). Mark unexecuted or mismatched checks INCONCLUSIVE.
2. Test effectiveness: if the core behavior were broken, which new/changed tests would still pass? Flag loose assertions, tautological expected values, excessive mocking, and implementation-coupled tests.
3. Blast radius and core premises: look beyond grep callers and identify the 1-2 core premises making this change safe. Grade each on the evidence ladder (L1 claimed, L2 file:line, L3 traced, L4 executed real code, L5 live repro). Run cheap scripts to reach L4 where possible; mark unverified premises UNPROVEN.
4. Blind spots: list high-risk paths unit tests miss (concurrency, state interleavings, legacy data, 7-point benchmark checks) and propose the cheapest test that catches real bugs (no brittle mocks).
```

### 2. Independent Live Acceptance (`/accept`)

```text
Run independent end-to-end live acceptance testing on git diff main...HEAD (never edit product code):
1. From the Accepted Requirement and diff, list acceptance items covering core happy paths, error/edge states, persisted side effects, and adjacent regressions.
2. Confirm the running binary/server reflects the latest branch changes (Doctor check), then exercise every item through real user entry points only (no internal setters or test backdoors).
3. Record exact actions, outputs, readback values, or screenshot paths. Before a verdict, every item must have proof or a recorded attempt. An unattempted item is INCONCLUSIVE with its remaining action, not BLOCKED; an attempted path stopped by a named prerequisite is BLOCKED. If you must stop early, return the partial matrix and remaining checklist with no terminal verdict.
4. Clean up only processes and scratch data you started, then report PASS / PASS+NOTES / FAIL / BLOCKED, reproduction steps for findings, uncovered scope, and a concise PR Evidence snippet.
```

### 3. Closing Briefing & Attention Audit (`/wrap-up`)

```text
Give me a read-only closing briefing (do not edit code or start new jobs):
1. Open with one short sentence stating what waits on me (or that nothing does).
2. Summarize what changed and what passed in under 100 plain words (omit commit hashes, raw build logs, and unneeded paths; show existing visuals first), noting bugs fixed along the way and any follow-up you can still finish yourself.
3. List every decision waiting on me with your recommendation, user impact, supporting evidence, and risk (even if low), so I can decide from this message alone.
4. End with an Attention section scanning actual session work and verification for the top 2-4 risks (weak evidence, skipped or substitute-surface checks, symptom patches, or easy-to-miss gaps).
```

### 4. Pre-Change Code & History Walkthrough (`/how-why`)

```text
Read-only exploration before touching any code on the target module/files:
1. How: give a senior-engineer onboarding walkthrough of entry points, runtime control/data flow, key types, state owners, invariants, and gotchas, citing exact file:line.
2. Why: trace git log, git blame, commits, and ADRs to explain why it is shaped this way. Separate recorded facts, explicit inferences, and unknowns, and state whether the original rationale still holds today.
3. Close with the top 3 constraints to respect before editing.
```

### 5. Pre-Review Cleanup (`/deslop`)

```text
Clean git diff main...HEAD (including working tree changes) before review:
1. Code slop: remove impossible-state guards, dead compatibility shims, thin wrappers, speculative abstractions, and unrelated edits.
2. Comments and suppressions: keep only license headers, public API docs, external dependency/platform quirks, issue/RFC constraint links, and style-only formatter ignores. Delete narrating comments and dead commented code; replace our-code surprise comments with minimal clarifying refactors; fix correctness suppressions; trace git history on constraint comments and propose type/test/lint encodings.
3. Prose slop: strip AI filler, inflated vocabulary, decorative emojis, and vague wrap-ups.
Re-run typecheck, lint, and affected tests, then report deletions, fixes, and verbatim check results.
```

### 6. Gate Remediation & Evidence Invalidation (`/remediate`)

```text
Triage and fix these findings at the root cause (never weaken tests or acceptance criteria; max 2 rounds on the same premise):
1. Classify each finding: Product Defect, Missing/Weak Test, Spec Ambiguity, Environment Blocker, or Disputed Note (decline with file:line/runtime proof).
2. Fix confirmed defects/tests/local setup cleanly and verify locally.
3. Compute which prior gates are now stale (Clean / Review / Audit / Accept) and tell me the exact earliest gate to resume from.
```
