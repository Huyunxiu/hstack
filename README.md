# hstack

> 中文版：[README.zh.md](./README.zh.md)

Personal Agent Skills kit built to pair with [`mattpocock/skills`](https://github.com/mattpocock/skills), closing the end-to-end engineering loop from pre-change code archaeology to live acceptance, closing briefings, and structural learning.

**Fully self-contained**: all checklists, evidence ladders, and acceptance workflows are inlined in each skill with zero runtime dependency on `pstack`.

## Three Entry Points

| Command | Style | When to Use | Example |
| :--- | :--- | :--- | :--- |
| `/dev-loop` | Step-by-step manual router | You want full control between steps across all 7 recipes and back-edges | `/dev-loop I finished implementing, what next?` |
| `/hstack-mode` | Human-gated recipe orchestrator | You want one prompt to match a recipe, pause at the Plan Gate, and gate through acceptance + remediation loops | `/hstack-mode add --json output; keep text byte-identical` |
| `/hstack-auto-mode` | Autonomous recipe orchestrator | You have a clear checkable finish condition and want end-to-end execution with automatic remediation loops | `/hstack-auto-mode fix retry duplicate bug and verify against sample input` |

## Closed-Loop Workflow (`mattpocock/skills` + `hstack`)

```text
  ┌────────────────────────── Evolve Feedback Loop ───────────────────────────┐
  ▼                                                                           │
[0. Frame]      /sharpen | /reframe (hstack, optional)                        │
  │                                                                           │
  ▼                                                                           │
[1. Understand] /how-why (hstack) -> Watch-outs Before Editing                │
  │                                                                           │
  ▼                                                                           │
[2. Align]      /grill-with-docs (matt or fallback) (+ /wayfinder /prototype) │
  │             [Plan Gate in /hstack-mode]                                   │
  ▼                                                                           │
[3. Build]      /to-spec -> /to-tickets -> /implement + /tdd (or fallback)    │
  │             (/diagnosing-bugs for hard defects)                           │
  │                                                                           │
  │   ┌─────── Gate / CI / Attention Back-Edge (/remediate, max 2x) ───────┐  │
  ▼   ▼        Invalidates stale gates -> resumes at earliest stale step   │  │
[4. Clean]      /deslop (hstack)                                           │  │
  │                                                                        │  │
  ▼                                                                        │  │
[5. Review]     /code-review (matt or fresh-context fallback) ─────────────┤  │
  │                                                                        │  │
  ▼                                                                        │  │
[6. Audit]      /audit-tests (hstack) ─────────────────────────────────────┤  │
  │               └── Follow-Up Leverage ──┐                               │  │
  ▼                                        ▼                               │  │
[7. Accept]     /accept (hstack) <── /setup-verify (hstack, drift loop) ───┤  │
  │               └── PR Evidence Block                                    │  │
  ▼                                                                        │  │
[8. Ship]       /pr (matt or /technical-writing fallback) ─────────────────┤  │
  │                                                                        │  │
  ▼                                                                        │  │
[9. Wrap Up]    /wrap-up (hstack) -> <100w + Decisions + Attention ────────┘  │
  │                                                                           │
  ▼                                                                           │
[10. Evolve]    /reflect (hstack) + /retro (matt) ────────────────────────────┘
                Turns Attention flags, Uncovered Scope, & Follow-Up Leverage
                into updated skills, lints, types, tests, and verify-<app>
```

**Accepted Requirement**: after a user clarification changes accepted behavior or non-goals, write it into the linked issue or repository spec. `/code-review` and `/accept` use that record as their requirement source, not a chat summary or prompt paraphrase.

**7 Named Recipes**: `Tiny Change`, `Investigation`, `Bug Fix`, `Feature`, `Refactoring`, `Performance`, and `Docs / Verify Setup`. Both `/hstack-mode` and `/hstack-auto-mode` resolve sibling `SKILL.md` files on disk and include standalone fallbacks when `mattpocock/skills` is not installed.

> **Shortcut after `/implement` or `/implement-spec`**: because those two `mattpocock/skills` commands already run an internal `code-review` at the end, still run `/deslop` afterward, then jump straight to `/audit-tests` if cleanup only removed comments, prose, or dead lines (or run a delta `/code-review <pre-deslop-sha>` if `/deslop` applied structural or suppression fixes). Orchestrators (`/hstack-mode`, `/hstack-auto-mode`) drive `/tdd` slices directly to avoid duplicate reviews.

## Skills

Every skill folder contains an authoritative English `SKILL.md` (loaded by agents) and a Chinese translation `SKILL.zh.md` (for human reference). All skills are user-invoked (`disable-model-invocation: true`), adding zero permanent context load and never interfering with `mattpocock/skills` auto-invocation.

| Skill | Stage | Summary | English | Chinese |
| :--- | :--- | :--- | :--- | :--- |
| `/how-why` | Before coding | Read-only walkthrough of how code works and git/PR history of why | [SKILL.md](skills/how-why/SKILL.md) | [SKILL.zh.md](skills/how-why/SKILL.zh.md) |
| `/deslop` | Before review | Remove AI code bloat, narrating comments, unsafe suppressions, and prose slop | [SKILL.md](skills/deslop/SKILL.md) | [SKILL.zh.md](skills/deslop/SKILL.zh.md) |
| `/audit-tests` | After review | Audit surface match, counterfactual test effectiveness, blast radius, and benchmarks | [SKILL.md](skills/audit-tests/SKILL.md) | [SKILL.zh.md](skills/audit-tests/SKILL.zh.md) |
| `/accept` | Before PR | Independent live end-to-end acceptance returning verdict and PR Evidence | [SKILL.md](skills/accept/SKILL.md) | [SKILL.zh.md](skills/accept/SKILL.zh.md) |
| `/remediate` | Gate back-edge | Fix findings from gates, CI, or PR reviews at root cause and compute invalidated gates | [SKILL.md](skills/remediate/SKILL.md) | [SKILL.zh.md](skills/remediate/SKILL.zh.md) |
| `/setup-verify` | Repo setup / upkeep | Generate and end-to-end prove a local `verify-<app>` guide and feature map | [SKILL.md](skills/setup-verify/SKILL.md) | [SKILL.zh.md](skills/setup-verify/SKILL.zh.md) |
| `/wrap-up` | Closing | Plain-language summary, decisions waiting on you, and Attention risk audit | [SKILL.md](skills/wrap-up/SKILL.md) | [SKILL.zh.md](skills/wrap-up/SKILL.zh.md) |
| `/reflect` | Retro & lock-in | Mine durable session learnings for skills and structurally lock repeated mistakes | [SKILL.md](skills/reflect/SKILL.md) | [SKILL.zh.md](skills/reflect/SKILL.zh.md) |
| `/sharpen` | Thinking helper | Deepen a task to expert standards without widening scope, then rewrite the prompt | [SKILL.md](skills/sharpen/SKILL.md) | [SKILL.zh.md](skills/sharpen/SKILL.zh.md) |
| `/reframe` | Thinking helper | Surface expert terminology and neighboring-field analogies, then rewrite the brief | [SKILL.md](skills/reframe/SKILL.md) | [SKILL.zh.md](skills/reframe/SKILL.zh.md) |
| `/technical-writing` | Writing & docs | Write or review docs, RFCs, READMEs, and PRs with layered clarity rules | [SKILL.md](skills/technical-writing/SKILL.md) | [SKILL.zh.md](skills/technical-writing/SKILL.zh.md) |
| `/dev-loop` | Loop router | Closed-loop router mapping all stages, back-edges, recipes, and fallbacks | [SKILL.md](skills/dev-loop/SKILL.md) | [SKILL.zh.md](skills/dev-loop/SKILL.zh.md) |
| `/hstack-mode` | Orchestrator | Human-gated recipe orchestrator with Plan Gate, gates, remediation loops, and resume state | [SKILL.md](skills/hstack-mode/SKILL.md) | [SKILL.zh.md](skills/hstack-mode/SKILL.zh.md) |
| `/hstack-auto-mode` | Orchestrator | Autonomous recipe orchestrator with Decision Trail, remediation loops, and live proof | [SKILL.md](skills/hstack-auto-mode/SKILL.md) | [SKILL.zh.md](skills/hstack-auto-mode/SKILL.zh.md) |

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
