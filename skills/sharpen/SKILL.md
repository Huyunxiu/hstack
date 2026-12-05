---
name: sharpen
description: "Make a task deeper rather than bigger, then rewrite the prompt."
disable-model-invocation: true
---

# Sharpen

Produce a deeper, higher-bar version of the user's task, not a wider one with extra scope.

## Steps

Before rewriting the prompt, answer four questions concretely:

1. **Expert standard**: what would a top practitioner in this field do here that the user is not asking for?
2. **Rawest source**: what is the rawest primary material they would start from instead of pre-digested summaries?
3. **Specific craft**: what concrete methods, checks, or tools would they use?
4. **Objective proof**: what external check (other than you or the user) would prove the result is right?

## Rewrite the Prompt

Rewrite the user's prompt to ask for those four things directly, keeping the original scope intact.

Include two explicit rules in the rewritten prompt:

- Prototype or test any choice an experiment can settle, and recommend an option based on observed results.
- Leave product or preference decisions that no experiment can settle for the user to choose.

## Recommended Next Step

Name the exact next slash command (`/how-why`, `/grill-with-docs`, `/hstack-mode`, or `/hstack-auto-mode`) and present the `Rewritten Prompt` directly in a copyable block ready to paste.

## Handoff Contract

- **Consumes**: raw task prompt.
- **Produces**: `Rewritten Prompt` covering expert standard, rawest primary source, specific craft, and objective proof.
- **Next**: pass the `Rewritten Prompt` into `/how-why`, `/grill-with-docs`, `/hstack-mode`, or `/hstack-auto-mode`.
