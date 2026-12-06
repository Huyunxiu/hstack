---
name: setup-verify
description: "Create or maintain a project-local live verification guide and feature map, proven end to end."
disable-model-invocation: true
---

# Setup Verify

Create or audit a repository-local live verification guide (`verify-<app>`) so every future acceptance pass drives the real app the same repeatable way.

## Mode Detection

Search the repository for an existing verification guide under `.agents/skills/verify-*/SKILL.md`, `.claude/skills/verify-*/SKILL.md`, `.cursor/skills/verify-*/SKILL.md`, or `docs/verify-*.md`.

- If none exists, run **Create Mode**.
- If one exists, run **Maintain Mode** (unless the user explicitly asks to create a new guide for another surface).

## Create Mode

### 1. Interview the Repository First

Answer these from the codebase before asking the user anything:

- **Surface**: what does a user touch (web UI, CLI/TUI, desktop app, API, library)? Pick the primary surface and list secondary ones.
- **Run**: exact build and startup commands from `package.json`, `Makefile`, `README`, or scripts, including ports, env vars, auth, and seed data.
- **Drive**: existing test or automation harnesses first (Playwright, Cypress, expect/PTY, curl/HTTP); otherwise pick the simplest repeatable driver for the surface.
- **Observe**: what proof can be captured (screenshots, terminal transcripts, HTTP bodies, exit codes, database/file readback).
- **Isolate**: can two instances run concurrently with separate ports and data dirs? If not, document that shared-instance driving must serialize.

Ask the user only what cannot be observed from code. If the repo does not build or start as-is, fix or report that prerequisite first.

### 2. Write the Verification Guide

Create `.agents/skills/verify-<app>/SKILL.md` with YAML frontmatter (`name: verify-<app>`, concise `description`, `disable-model-invocation: true`) and concrete, placeholder-free sections:

- **Launch**: start from a clean/empty data dir through migrations and seeding until usable (not just listening on a port). Include exact readiness signals.
- **Doctor**: one read-only check proving the instance is worth driving (process up, current build/version, expected port/dir, valid auth).
- **Drive**: exact commands or stable selectors (ARIA labels, data attributes, subcommands, routes), never brittle screen coordinates.
- **Evidence**: where artifacts are saved and what counts as proof (real user path, action plus resulting state plus persisted side effects, verifying `--dry-run` skips side effects). Every proof must be able to fail: state the observation that changes if the behavior disappears. A probe that passes with the behavior removed is drift, not proof.
- **Cleanup**: tear down only processes and scratch data started by the run, never blanket-kill by process name, and never delete saved evidence.
- **Helpers**: any helper scripts placed in `scripts/` must be executable and documented with exact invocations.

### 3. Seed the Feature Map

Create `.agents/skills/verify-<app>/features/README.md` plus files for the top 3 to 5 user-facing features. Each feature file contains four sections: `Sub-features`, `How to get to it (user POV)`, `Driving it with <harness>`, and `Gotchas`.

### 4. Prove It End to End Before Handoff

Execute your own generated instructions once end to end:

1. Launch the app.
2. Run Doctor.
3. Drive at least one mapped feature live.
4. Capture evidence.
5. Run Cleanup, then verify the captured evidence still exists on disk.

Fix any failure in the guide and re-run Cleanup after failed attempts so no stray process or port remains. An unexecuted verification guide is a draft, not a deliverable.

## Maintain Mode

1. **Never edit product code**: edit only the verification guide directory (`SKILL.md`, `features/`, and its own helpers). If live testing catches a broken app behavior, report it as a product regression instead of editing the guide to hide it.
2. **Audit feature map vs source**: check the index for missing or dead entries. If the map has multiple features, spawn parallel read-only subagents with **fresh context windows** (one per feature) to verify entry points and flag doc drift.
3. **Run one live pass**: Launch, Doctor before driving (and after any failure), exercise every mapped feature, capture proof, and clean up without deleting proof. Before recording a pass, confirm the driver reached the event under test: a PASS written before the action proves nothing. Mark genuinely unreachable features `BLOCKED` with the exact missing prerequisite and attempted route.
4. **Report verdict**: `clean` (full coverage, no drift), `changed` (proven guide or helper corrections applied and re-verified live), or `blocked` (names the exact blocker or product regression found).

## Recommended Next Step

End with **Recommended Next Step**: name `/accept` (when Create Mode succeeds or Maintain Mode returns `clean` / `changed`) or `/remediate` (when Maintain Mode returns `blocked` on a product regression), plus one paste-ready prompt referencing the guide path or regression.

## Handoff Contract

- **Consumes**: repository codebase, existing `verify-*` guide (Maintain Mode), and guide drift or `Follow-Up Leverage` flagged by `/accept` or `/audit-tests`.
- **Produces**: end-to-end proven `.agents/skills/verify-<app>/SKILL.md`, `features/` map, and verdict (`clean` / `changed` / `blocked`).
- **Next**:
  - `clean` or `changed` -> `/accept` to verify branch changes using the updated guide.
  - `blocked` (product regression) -> `/remediate` to fix the product defect before re-running `/setup-verify` or `/accept`.
