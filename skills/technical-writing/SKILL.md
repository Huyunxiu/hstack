---
name: technical-writing
description: "Write or review technical docs, RFCs, READMEs, and PR bodies using layered clarity standards."
disable-model-invocation: true
---

# Technical Writing

Write so a tired engineer understands on the first read.

- Cut every word that does no work.
- Prefer plain everyday words ("use", not "utilize").
- Name real symbols, files, flags, and commands rather than descriptions or synonyms.
- Avoid invented jargon. Say what a named pattern means on first use.
- Be concrete: write "a column rename fails the build", not "schema changes can cause issues".
- When a rule makes a sentence worse, fix the sentence another way or leave it alone.

## 1. Pick One Mode First (Diataxis)

Each document serves one mode. Do not mix modes in one page; split and link instead.

- **Tutorial (learning by doing)**: state what the learner builds, give concrete steps with visible results, and limit explanation to one clause plus a link.
- **How-to (steps to a goal)**: solve a specific task, assume competence, keep to actions and valid forks.
- **Reference (facts for lookup)**: describe accurately and concisely, mirroring the structure of the thing described.
- **Explanation (understanding and why)**: cover one bounded topic with design decisions, history, constraints, and alternatives. Opinions belong here and nowhere else.

## 2. Write to the Reader (Developer Style)

- Address the reader as "you" in present tense, using active voice.
- Write procedures as direct commands. Put conditions before actions, and the common case first.
- Cut filler and fluff ("please", "simply", "easily", "quickly", "in order to", "it is important to note that").
- Do not pre-announce sections, and vary sentence length and openings.
- Keep headings in sentence case with one H1 per page and no skipped levels.
- Use numbered lists for ordered steps and bullets for everything else, with parallel phrasing.
- Put code, flags, and paths in code font; put UI labels in bold; link with text that names the destination.

## 3. Keep Statements Single-Load (STE Clarity)

- Keep one instruction or thought per sentence.
- Split instructions over about 20 words and explanatory sentences over about 25 words.
- Place warnings or preconditions before the step they guard.
- Keep articles ("a", "the") and structural words ("that") where omitting them creates ambiguity.
- Use one consistent name for each concept everywhere.

## 4. Leave No Sentence Ambiguous (Global English)

- Place modifiers like "only" and "not" directly next to the word they modify.
- Break up long noun strings.
- Make every "it", "this", and "they" point to one unambiguous noun; never point "this" at a whole clause.
- Use periods instead of semicolons, slashes, `(s)`, or em-dashes. Make parentheticals complete or cut them.
- Avoid idioms, colloquialisms, metaphors, and Latin abbreviations (`e.g.`, `i.e.`, `etc.`).

## 5. Strip AI Tells and Respect Repo Hygiene

Remove common AI prose tells from every doc, README, RFC, commit message, and PR description:

- Remove inflated AI vocabulary (`delve`, `crucial`, `leverage`, `underscore`, `landscape`, `foster`, `enhance`, `paradigm`, `vibrant`, `testament`).
- Remove trailing `-ing` filler clauses ("highlighting...", "ensuring..."), forced triads, `not just X, but Y` framing, decorative emojis, excessive bolding, and generic wrap-up conclusions.
- Keep PR descriptions under a one-minute briefing; link raw logs, SHA lists, and metric tables instead of pasting them inline.
- Verify every file path, count, and command in the document is accurate at the commit that lands it.

## Recommended Next Step

End with **Recommended Next Step**: name `/pr` (for PR descriptions) or `/deslop` / `/wrap-up` (for repository docs), plus one paste-ready prompt.

## Handoff Contract

- **Consumes**: target document, RFC, README, or PR body, plus `PR Evidence Block` from `/accept` when shaping PR descriptions.
- **Produces**: clarity-reviewed or rewritten document with verified paths, counts, and commands.
- **Next**: for PR descriptions -> Ship (`/pr`); for repository docs -> `/deslop` (prose check) or `/wrap-up`.
