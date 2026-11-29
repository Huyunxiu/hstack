# hstack

> 中文版：[README.zh.md](./README.zh.md)

Personal Agent Skills kit built to pair with [`mattpocock/skills`](https://github.com/mattpocock/skills), closing the end-to-end engineering loop from pre-change code archaeology to live acceptance, closing briefings, and structural learning.

**Fully self-contained**: all checklists, evidence ladders, and acceptance workflows are inlined in each skill with zero runtime dependency on `pstack`.

## Three Entry Points

| Command | Style | When to Use | Example |
| :--- | :--- | :--- | :--- |
| `/dev-loop` | Step-by-step manual router | You want full control between steps and only need to know which skill fits next | `/dev-loop I finished implementing, what next?` |
| `/hstack-mode` | Human-gated orchestrator | You want one prompt to drive the loop, pausing at the Plan Gate before writing code | `/hstack-mode add --json output; keep text byte-identical` |
| `/hstack-auto-mode` | Autonomous orchestrator | You have a clear checkable finish condition and want end-to-end execution through live acceptance | `/hstack-auto-mode fix retry duplicate bug and verify against sample input` |

## Closed-Loop Workflow (Matt + hstack)

```text
[0. Frame]      /sharpen | /reframe (hstack, optional)   Deepen shallow tasks and surface expert terms
      │
      ▼
[1. Understand] /how-why (hstack)              Read-only runtime walkthrough and git/PR history
      │
      ▼
[2. Align]      /grill-with-docs (matt)        Sharpen requirements into GLOSSARY.md and ADRs
      │         (+ /wayfinder /prototype /research)
      ▼
[3. Build]      /to-spec -> /to-tickets -> /implement or /implement-spec (+ /tdd) (matt)
      │         (/diagnosing-bugs for hard defects)
      ▼
[4. Clean]      /deslop (hstack)               Strip AI code bloat, narrating comments, and prose slop
      │
      ▼
[5. Review]     /code-review (matt)            Static Standards + Spec diff review
      │
      ▼
[6. Audit]      /audit-tests (hstack)          Surface match + test effectiveness + blast radius + benchmarks
      │
      ▼
[7. Accept]     /accept (hstack)               Independent live end-to-end acceptance + PR proof
      │         (run /setup-verify once per repo to generate and verify local verify-<app> guides)
      ▼
[8. Ship]       /pr (matt)                     Write PR body reusing verified Evidence from /accept
      │
      ▼
[9. Wrap Up]    /wrap-up (hstack)              1-minute plain summary + pending calls + Attention audit
      │
      ▼
[10. Evolve]    /retro (matt) + /reflect (hstack)
                + periodic /improve-codebase-architecture (matt)
                Turn session friction into skills and lock repeated mistakes in architecture/types/lint/tests
```

**Back-edge**: `/code-review`, `/audit-tests`, and `/accept` only report. When a finding needs code, run `/remediate` (`hstack`). It gives every finding a disposition, dispatches fixes to a fresh context, re-proves each fix against its own check, and invalidates every gate verdict made on the previous diff, so the loop re-enters at Build instead of re-running only the failed gate.

Every skill also runs standalone: the diagram above is one recipe, not a requirement. [docs/skill-contracts.md](docs/skill-contracts.md) records what each skill needs and produces, and [skills/dev-loop/recipes/](skills/dev-loop/recipes/) holds optional orders validated by `scripts/check-contracts.py`.

## Skills

Every skill folder contains an authoritative English `SKILL.md` (loaded by agents) and a Chinese translation `SKILL.zh.md` (for human reference). All skills are user-invoked (`disable-model-invocation: true`), adding zero permanent context load and never interfering with `mattpocock/skills` auto-invocation.

| Skill | Stage | Summary | English | Chinese |
| :--- | :--- | :--- | :--- | :--- |
| `/how-why` | Before coding | Read-only walkthrough of how code works and git/PR history of why | [SKILL.md](skills/how-why/SKILL.md) | [SKILL.zh.md](skills/how-why/SKILL.zh.md) |
| `/deslop` | Before review | Remove AI code bloat, narrating comments, unsafe suppressions, and prose slop | [SKILL.md](skills/deslop/SKILL.md) | [SKILL.zh.md](skills/deslop/SKILL.zh.md) |
| `/audit-tests` | After review | Audit surface match, counterfactual test effectiveness, blast radius, and benchmarks | [SKILL.md](skills/audit-tests/SKILL.md) | [SKILL.zh.md](skills/audit-tests/SKILL.zh.md) |
| `/remediate` | After review | Triage review, audit, and acceptance findings, then fix and re-gate the current diff | [SKILL.md](skills/remediate/SKILL.md) | [SKILL.zh.md](skills/remediate/SKILL.zh.md) |
| `/accept` | Before PR | Independent live end-to-end acceptance returning verdict and PR Evidence | [SKILL.md](skills/accept/SKILL.md) | [SKILL.zh.md](skills/accept/SKILL.zh.md) |
| `/setup-verify` | Repo setup / upkeep | Generate and end-to-end prove a local `verify-<app>` guide and feature map | [SKILL.md](skills/setup-verify/SKILL.md) | [SKILL.zh.md](skills/setup-verify/SKILL.zh.md) |
| `/wrap-up` | Closing | Plain-language summary, decisions waiting on you, and Attention risk audit | [SKILL.md](skills/wrap-up/SKILL.md) | [SKILL.zh.md](skills/wrap-up/SKILL.zh.md) |
| `/reflect` | Retro & lock-in | Mine durable session learnings for skills and structurally lock repeated mistakes | [SKILL.md](skills/reflect/SKILL.md) | [SKILL.zh.md](skills/reflect/SKILL.zh.md) |
| `/sharpen` | Thinking helper | Deepen a task to expert standards without widening scope, then rewrite the prompt | [SKILL.md](skills/sharpen/SKILL.md) | [SKILL.zh.md](skills/sharpen/SKILL.zh.md) |
| `/reframe` | Thinking helper | Surface expert terminology and neighboring-field analogies, then rewrite the brief | [SKILL.md](skills/reframe/SKILL.md) | [SKILL.zh.md](skills/reframe/SKILL.zh.md) |
| `/technical-writing` | Writing & docs | Write or review docs, RFCs, READMEs, and PRs with layered clarity rules | [SKILL.md](skills/technical-writing/SKILL.md) | [SKILL.zh.md](skills/technical-writing/SKILL.zh.md) |
| `/dev-loop` | Loop router | Joint router across `mattpocock/skills` and `hstack` recommending the next command | [SKILL.md](skills/dev-loop/SKILL.md) | [SKILL.zh.md](skills/dev-loop/SKILL.zh.md) |
| `/hstack-mode` | Orchestrator | Human-gated end-to-end orchestrator (Plan Gate -> build -> review -> audit -> accept -> wrap-up) | [SKILL.md](skills/hstack-mode/SKILL.md) | [SKILL.zh.md](skills/hstack-mode/SKILL.zh.md) |
| `/hstack-auto-mode` | Orchestrator | Autonomous end-to-end orchestrator running from goal lock through live acceptance | [SKILL.md](skills/hstack-auto-mode/SKILL.md) | [SKILL.zh.md](skills/hstack-auto-mode/SKILL.zh.md) |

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
1. From the requirement and diff, list acceptance items covering core happy paths, error/edge states, persisted side effects, and adjacent regressions.
2. Confirm the running binary/server reflects the latest branch changes (Doctor check), then exercise every item through real user entry points only (no internal setters or test backdoors).
3. Record exact actions, outputs, readback values, or screenshot paths. Mark unreachable paths BLOCKED with the missing precondition; never weaken criteria.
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
