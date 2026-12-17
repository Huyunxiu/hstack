# hstack

> 中文版：[README.zh.md](./README.zh.md)

Personal Agent Skills kit built to pair with [`mattpocock/skills`](https://github.com/mattpocock/skills) and adapted from [`pstack`](https://github.com/cursor/plugins/tree/main/pstack), closing the end-to-end engineering loop from pre-change code archaeology to live acceptance, remediation, and closing briefings.

**Fully self-contained**: all checklists, evidence ladders, recipes, and acceptance workflows are rewritten and inlined in each skill with zero runtime dependency on `pstack`.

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

**7 Named Recipes**: `Tiny Change`, `Investigation`, `Bug Fix`, `Feature`, `Refactoring`, `Performance`, and `Docs / Verify Setup`. `/hstack-mode` resolves sibling `SKILL.md` files on disk, includes standalone fallbacks when `mattpocock/skills` is not installed, and loads specialized guides on demand from [`skills/hstack-mode/recipes/`](skills/hstack-mode/recipes/) with zero upfront context load.

> **Two build paths, one gate order**: when Stage 3 uses `/implement` or `/implement-spec`, settle any hard initial `/code-review` defects first (max 2 rounds via `/remediate` + delta `/code-review <pre-remediate-sha>`), then run `/deslop` once before `/audit-tests` (comment/prose/dead-code cleanup skips re-review straight to `/audit-tests`). When Stage 3 uses manual `/tdd`, `/diagnosing-bugs`, or `/hstack-mode`, run `/deslop` -> `/code-review <base>` -> `/audit-tests`.

## Skills

Every skill folder contains an authoritative English `SKILL.md` (loaded by agents) and a Chinese translation `SKILL.zh.md` (for human reference). All skills are user-invoked (`disable-model-invocation: true`), adding zero permanent context load and never interfering with `mattpocock/skills` auto-invocation.

| Skill | Stage | Summary | English | Chinese |
| :--- | :--- | :--- | :--- | :--- |
| `/how-why` | Before coding | Read-only walkthrough of how code works and git/PR history of why | [SKILL.md](skills/how-why/SKILL.md) | [SKILL.zh.md](skills/how-why/SKILL.zh.md) |
| `/deslop` | Post-implement / pre-audit | Remove AI code bloat, narrating comments, unsafe suppressions, and prose slop | [SKILL.md](skills/deslop/SKILL.md) | [SKILL.zh.md](skills/deslop/SKILL.zh.md) |
| `/audit-tests` | After Clean / Review | Audit surface match, counterfactual test effectiveness, blast radius, and benchmarks | [SKILL.md](skills/audit-tests/SKILL.md) | [SKILL.zh.md](skills/audit-tests/SKILL.zh.md) |
| `/accept` | Before PR | Independent live end-to-end acceptance returning verdict and PR Evidence | [SKILL.md](skills/accept/SKILL.md) | [SKILL.zh.md](skills/accept/SKILL.zh.md) |
| `/remediate` | Gate back-edge | Fix findings from gates, CI, or PR reviews at root cause and compute invalidated gates | [SKILL.md](skills/remediate/SKILL.md) | [SKILL.zh.md](skills/remediate/SKILL.zh.md) |
| `/setup-verify` | Repo setup / upkeep | Generate and end-to-end prove a local `verify-<app>` guide and feature map | [SKILL.md](skills/setup-verify/SKILL.md) | [SKILL.zh.md](skills/setup-verify/SKILL.zh.md) |
| `/wrap-up` | Closing | Plain-language summary, decisions waiting on you, and Attention risk audit | [SKILL.md](skills/wrap-up/SKILL.md) | [SKILL.zh.md](skills/wrap-up/SKILL.zh.md) |
| `/hstack-help` | Loop router | Closed-loop router mapping all stages, back-edges, recipes, and fallbacks | [SKILL.md](skills/hstack-help/SKILL.md) | [SKILL.zh.md](skills/hstack-help/SKILL.zh.md) |
| `/hstack-mode` | Orchestrator | Recipe orchestrator with Plan Gate, `auto` / `auto-pr` (to PR Ready), gates, remediation loops, and resume state | [SKILL.md](skills/hstack-mode/SKILL.md) | [SKILL.zh.md](skills/hstack-mode/SKILL.zh.md) |

## Daily Usage (`/hstack-mode`)

Three execution levels: **default** (pause at Plan Gate before editing), **`auto`** (autonomous local run, pause before push/PR), and **`auto-pr`** (autonomous through all gates up to **PR Ready**, never auto-merge). Under `auto-pr`, execution pauses cleanly (keeping the PR draft and emitting `Resume State`) on `2/2` unresolved defects, unreproducible bugs or pre-existing `main` defects, spec ambiguity, missing credentials/access, or critical `/wrap-up` `Attention` flags.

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

**Habits that save rework**:
- Run `/setup-verify` once per repository so `/accept` and `auto-pr` reuse a proven `verify-<app>` guide instead of guessing launch and test commands.
- State a checkable finish condition (observed behavior or command output) instead of hand-writing steps.
- Paste the emitted `Resume State` block into a fresh session to continue after any blocker or pause.
- Use `/hstack-help` whenever you prefer driving steps manually (`/grill-with-docs -> /implement(-spec) -> /deslop -> /audit-tests -> /accept -> /pr`).

## Installation and Updates

> **Optional companion**: `hstack` pairs best with [`mattpocock/skills`](https://github.com/mattpocock/skills) (`npx skills@latest add mattpocock/skills`). Without it, `/hstack-mode` and `/hstack-help` fall back automatically to built-in standalone instructions.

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

# Create symlinks in default directories (pass --force to overwrite collisions)
./scripts/link-skills.sh

# Link into custom directories (repeatable --dest)
./scripts/link-skills.sh --dest ~/.cursor/skills --dest /path/to/project/.agents/skills

# Remove symlinks pointing into this repository (also supports --dest)
./scripts/link-skills.sh --unlink
```

Because entries are symlinks, pulling or editing this repo takes effect immediately. Re-run `./scripts/link-skills.sh` after adding or renaming a skill.

## Acknowledgements & Upstream Baseline

This repository exists to pair with Matt Pocock's [`mattpocock/skills`](https://github.com/mattpocock/skills) by adapting the engineering disciplines, verification checklists, recipes, and orchestration patterns pioneered in [`pstack`](https://github.com/cursor/plugins/tree/main/pstack) into standalone, self-contained skills.

Huge thanks to:
- **Matt Pocock** for [`mattpocock/skills`](https://github.com/mattpocock/skills) (the paired core workflow library that `hstack` complements without reusing its skill names).
- **Lauren Tan (`poteto`) and the Cursor team** for [`pstack`](https://github.com/cursor/plugins/tree/main/pstack) in [`cursor/plugins`](https://github.com/cursor/plugins) (the upstream inspiration for `hstack`'s audit, acceptance, cleanup, forensics, interrogation, and orchestration disciplines).

### Current Upstream Reference Pins

Pinned in [`upstream.json`](upstream.json) (synced `2026-12-17`) for future upstream diffs:

| Upstream | Repository | Version | Pinned Commit | Commit Date | Role |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `mattpocock/skills` | https://github.com/mattpocock/skills | `1.3.2` (`v1.3.2-40-g72188b2`) | [`72188b2`](https://github.com/mattpocock/skills/commit/72188b29f453b07d5759c56e303e1542cb1cea92) | `2026-12-04` | Paired skill library |
| `pstack` (`cursor/plugins`) | https://github.com/cursor/plugins/tree/main/pstack | `0.15.51` | [`a0ddd1a`](https://github.com/cursor/plugins/commit/a0ddd1a6e4d568ff68fd6a7c3612192808f19c8e) (`pstack/`: [`aa9d1df`](https://github.com/cursor/plugins/commit/aa9d1dfec8a1e0a24e6cd71fb4f85d8ce66e75cb)) | `2026-12-04` (`pstack/`: `2026-12-03`) | Adapted skills, recipes, and principles |

To inspect what changed upstream since these pins on your next sync, run `./scripts/diff-upstream.sh --fetch`.
