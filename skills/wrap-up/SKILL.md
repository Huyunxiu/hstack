---
name: wrap-up
description: "Summarize what changed in plain words, list decisions waiting on you, and audit Attention risks."
disable-model-invocation: true
---

# Wrap Up

Deliver a concise, plain-language closing briefing so the human understands what actually happened, can make every pending decision from this reply alone, and sees the highest-risk gaps audited independently.

## Constraints

1. **Strictly read-only**: do not edit code, start apps, run new jobs, or modify PRs in this turn. Summarize and audit only from verified facts already observed in this session or repo state.
2. **Plain human voice**: write the way one engineer catches up another verbally. Omit commit hashes, build numbers, raw commands, and file paths unless the human needs one to make a decision.
3. **Never hide pending calls**: never mark an item `done` while it still waits on a human decision or unverified check.

## Gather Facts First

Before writing, verify the real state of:

- Every task the user asked for since the start of the effort (or since their last major instruction).
- Any screenshots, recordings, or diagrams already produced (never invent visuals or cite nonexistent files).
- Every genuine human decision waiting on the user (merge, approve, product tradeoff, irreversible step, or missing access). Work the agent can complete itself is not a decision item.
- Actual session actions and verification evidence for the Attention audit.

## Attention Risk Audit (Before Answering)

Spawn a read-only subagent with a **fresh context window** (prefer a different model vendor if the harness supports choosing one; if running on the same model, explicitly state `self-audited`) to review the session's actual work and evidence against four questions:

1. Which decisions or claims rest on weak or absent evidence?
2. Which verification steps were skipped, ran on the wrong surface, or lacked live confirmation?
3. Which choices look risky in hindsight (premature abstraction, scope creep, symptom patching)?
4. What gap would a human miss on a quick skim?

Keep the top 2 to 4 concrete flags. Use `No flags` only when the audit genuinely found none.

## Reply Structure

### 1. Opening Line

One short sentence naming what waits on the user, or stating that nothing waits on the user.

### 2. What Happened (Under 100 Words, Visuals First)

- Embed or link any existing screenshots, recordings, or concise diagrams that explain the change.
- Give one plain-spoken bullet per requested item stating the outcome and status (`done`, `failed`, `not checked`, or `waiting on you`), plus any bug found and fixed along the way.
- Add up to 3 short bullets for surprises or facts that change what the user knows.
- Add one line naming any remaining cleanup or follow-up the agent can still do itself.

### 3. Decisions Waiting on You

List every real human call (omit this section if nothing waits on the user). For each item include:

- **The call**: what the user needs to decide or approve (with PR/issue link or name if applicable).
- **Recommendation**: your concrete pick and why.
- **User impact**: what changes for users or callers.
- **Evidence**: the real proof behind your pick (write `unknown` if missing).
- **Risk**: concrete downside, even when low.

### 4. Attention

- Lead with the reviewer tag (`reviewed by <model>` or `self-audited`).
- List 2 to 4 sharp risk flags pointing to specific files, checks, or skipped steps (or `No flags`).

### 5. Recommended Next Step

- Name `/remediate` if any critical pre-merge `Attention` flag exists, `/reflect` (plus `/retro` if installed) if the session had rework, friction, or `Attention` flags, or state that no further skill is needed when clean; include one paste-ready prompt naming those exact flags.

## Handoff Contract

- **Consumes**: session tasks, gate verdicts (`/code-review`, `/audit-tests`, `/accept`, `/remediate`), existing visuals/proofs, and `PR Evidence Block`.
- **Produces**: `Opening Line`, `What Happened (<100 words)`, `Decisions Waiting on You`, and fresh-context `Attention` flags.
- **Next**:
  - Critical unmitigated `Attention` flag before merge -> `/remediate`, then re-run invalidated gates.
  - Completed or paused effort with rework, friction, or `Attention` flags -> `/reflect` (and `/retro` if using `mattpocock/skills`).
