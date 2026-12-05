---
name: how-why
description: "Read-only walkthrough of how existing code works and git/PR archaeology of why it is shaped that way."
disable-model-invocation: true
---

# How & Why

Build a reliable mental model of existing code and its historical rationale before touching anything.

## Rules

1. **Strictly read-only**: explore code and repository history without modifying any file.
2. **State scope if ambiguous**: if the target is underspecified, state your interpretation up front and proceed; the user can redirect.
3. **Protect the main context**: spawn a read-only subagent with a **fresh context window** to do the code exploration and git archaeology so intermediate file reads do not bloat the main conversation.
4. **Separate fact from inference**: cite exact `file:line`, commit SHAs, PR numbers, or ADRs. Label inferences explicitly, and state plainly where the record is silent.

## Modes

Run both **How** and **Why** by default. If the user asks only how something works or only why a choice exists, run that part and keep the output focused.

### How (Current Mechanics from Code)

Explain the subsystem at the level of a senior engineer onboarding a teammate:

- Entry points and callers.
- Runtime control flow and data flow (include a small call tree or sequence sketch if helpful).
- Key types, state owners, and module/package boundaries.
- Invariants, implicit contracts, and non-obvious edge cases or placement constraints.
- Cite every claim with real `file:line` references.

### Why (Historical Rationale from Record)

Answer from the historical record, not guesses from current code alone:

- Trace `git log -S`, `git log -L`, `git blame`, commit messages, ADRs, `GLOSSARY.md`, and PR discussions (via `gh` if available and relevant).
- Find the commit or PR that introduced the behavior and subsequent commits that tightened thresholds, added workarounds, or fixed regressions.
- Structure findings into:
  - **Recorded facts**: what authors and discussions actually stated, with commit/PR citations.
  - **Inferences**: clearly marked hypotheses where intent was not spelled out.
  - **Unknowns**: questions the historical record does not answer.
- Answer explicitly whether the original reason still holds under today's code and constraints.

## Output Format

1. **Mental Model Summary**: 3 to 5 sentences giving the core takeaway.
2. **How**: runtime flow, state ownership, and key boundaries (`file:line` cited).
3. **Why**: historical origin, evolution, recorded facts vs inferences vs unknowns, and whether the rationale still holds.
4. **Watch-outs Before Editing**: top 3 concrete constraints, invariants, or regression traps to respect before making changes.
5. **Recommended Next Step**: name the exact next slash command from `Handoff Contract` (`/grill-with-docs`, `/diagnosing-bugs`, `/hstack-mode`, or `/implement`) and provide one paste-ready prompt carrying the Top 3 `Watch-outs Before Editing`.

## Handoff Contract

- **Consumes**: target module/files (and optionally `Rewritten Prompt` from `/sharpen` or `Rewritten Description` from `/reframe`).
- **Produces**: `Mental Model Summary`, `How`, `Why`, and `Watch-outs Before Editing` (Top 3 constraints).
- **Next**: carry `Watch-outs Before Editing` as non-negotiable constraints into Alignment (`/grill-with-docs` or Plan Gate), Build, `/deslop`, `/code-review`, and `/remediate`.
