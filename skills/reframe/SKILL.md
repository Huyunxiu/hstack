---
name: reframe
description: "Surface expert terminology and neighboring-field analogies for a problem, then rewrite the brief."
disable-model-invocation: true
---

# Reframe

Equip the user with the exact expert vocabulary for what they are building, grounded in their own files, code, and problem statement rather than a generic summary.

## Disambiguate First

If the user's description could refer to more than one distinct problem:

1. List the 2 to 3 candidate problems, each with the single expert term that names it and the observable sign that distinguishes it from the others.
2. Focus on the most likely one and state why you chose it.

## Four-Part Breakdown

1. **8 to 12 Expert Terms** (ranked by how much each changes what gets built). For each term, give:
   - The term and its meaning in one plain sentence.
   - Which part of the user's description or code it names.
   - One real project, paper, or system that uses the term that way (verify any link before citing it; drop any citation or link you cannot verify).
   - What knowing that term lets the user ask an agent for.
2. **2 to 3 Neighboring Fields** that solved the same shape of problem under different names. For each field, state:
   - What carries over cleanly.
   - Where the analogy breaks down.
   - Which useful terms carry back into this work.
3. **Missing Concerns**: name the critical edge cases, invariants, or failure modes the user did not mention but should care about.
4. **Rewritten Description**: rewrite the user's original description using the sharpened vocabulary.
5. **Recommended Next Step**: name the exact next slash command (`/grill-with-docs`, `/how-why`, or `/hstack-mode`) and provide one paste-ready prompt using `Rewritten Description` and `Missing Concerns`.

Keep every line concrete and cut padding. Never fabricate citations or URLs.

## Handoff Contract

- **Consumes**: fuzzy problem description and relevant repository files.
- **Produces**: `Expert Terms`, `Neighboring Fields`, `Missing Concerns`, and `Rewritten Description`.
- **Next**: pass `Rewritten Description` and `Missing Concerns` into `/grill-with-docs`, `/how-why`, or `/hstack-mode`.
