# hstack

Personal Agent Skills repository built to pair with `mattpocock/skills` and close the end-to-end engineering loop.

## Repository Structure

Every skill lives under `skills/<name>/` and contains three files:

- `SKILL.md`: Authoritative English skill loaded by agents.
- `SKILL.zh.md`: Synchronized Chinese translation for human reference.
- `agents/openai.yaml`: Codex UI metadata (`display_name`, `short_description`, and `policy.allow_implicit_invocation`).

`AGENTS.md` is a symlink to `CLAUDE.md`.

## Invocation Policy

All skills in this repository are user-invoked:

- Set `disable-model-invocation: true` in `SKILL.md` frontmatter.
- Set `policy.allow_implicit_invocation: false` in `agents/openai.yaml`.
- Write `description` as a concise human-facing one-line summary without trigger lists.

This keeps permanent context load at zero and prevents hijacking `mattpocock/skills` auto-invocation. When referencing sibling user-invoked skills (`mattpocock/skills` or `hstack`), `hstack-help` phrases them as commands for the human to run, while `hstack-mode` resolves and reads the installed `SKILL.md` files on disk (with inline fallbacks) instead of calling the `Skill` tool on user-invoked skills.

## Core Engineering Rules

1. **Zero `pstack` dependency**: Every skill must be self-contained. Inline all checklists, rules, and workflows instead of referencing `pstack` skill names or commands.
2. **Name hygiene**: Never collide with skill names in `mattpocock/skills` (`ask-matt`, `grill-with-docs`, `to-spec`, `to-tickets`, `implement`, `implement-spec`, `tdd`, `code-review`, `pr`, `retro`, `diagnosing-bugs`, `research`, `prototype`, `wayfinder`, `triage`, `improve-codebase-architecture`, `handoff`, `grill-me`, `grilling`, `domain-modeling`, `codebase-design`, `teach`, `to-questionnaire`, `wait-what`, `wizard`, `writing-for-agents`, `setup-matt-pocock-skills`).
3. **Fresh context for subagents**: Whenever a skill dispatches a subagent for review, audit, acceptance, or exploration, state explicitly to start it with a fresh context window so author assumptions do not leak into the check.
4. **Prose quality**: Keep steps concrete with verifiable completion criteria. Avoid filler, AI tells, and em-dashes.
5. **Closed-loop handoffs**: Every leaf skill names any upstream artifacts it consumes in its setup/scope step and ends standalone runs with a `Recommended Next Step` naming the next slash command plus a paste-ready prompt (omitted when orchestrated by `/hstack-mode`). Gate or review failures route through `/remediate` with explicit evidence invalidation rather than ad-hoc retries; full loop routing lives in `hstack-help` and `hstack-mode`.

## Upstream Sources

hstack adapts from two skill repositories, pinned in `upstream.json`:

- `mattpocock/skills`: the paired library. hstack fills its gaps and never reuses its skill names.
- `cursor/plugins`: `pstack/skills`, rewritten into self-contained hstack skills. `adaptedFrom` maps each hstack skill to the pstack skills behind it.

Run `./scripts/diff-upstream.sh` to print what changed upstream since the recorded commits. Add `--fetch` to compare against `origin/<ref>`, `--patch` for full diffs, or `--source <id>` to check one repository. After adopting an upstream change, update `commit`, `commitDate`, and `syncedAt` in `upstream.json` in the same commit as the skill change.

## Keeping Files in Sync

Whenever you add, rename, or change the behavior of a skill:

1. Update its `SKILL.zh.md` and `agents/openai.yaml`.
2. Update `.claude-plugin/plugin.json` (`skills` array).
3. Update `skills/hstack-help/SKILL.md` and `skills/hstack-help/SKILL.zh.md`.
4. Update `README.md` and `README.zh.md`.
5. Re-run `./scripts/link-skills.sh` to refresh local symlinks.
6. If the change adapts upstream material, refresh `upstream.json` (`commit`, `commitDate`, `syncedAt`).
