# Forensics Discipline (Runtime & Offline Traces)

Strictly read-only diagnosis: never edit product code unless the user routes to `Bug Fix` or `Performance` afterward. Deliverable is a cited diagnosis naming exact `file:symbol:line` and artifact paths.

## Mode A: Live Runtime Forensics

Use for spinning processes, memory leaks, visual glitches, or deadlocks:

1. **Capture a live signal on the matching surface**: CPU profile, heap snapshot, browser/CDP trace, or thread dump. Never theorize from source without a live capture.
2. **Reduce inside a fresh-context subagent**: parse large captures in a read-only subagent so raw artifacts do not bloat the main window; return only the reduced smoking gun (hot path function, retainer chain to GC root, or runaway loop).
3. **Prove the mechanism cheaply**: confirm the hypothesis with targeted runtime instrumentation, trace filtering, or a live diagnostic probe before proposing a fix.
4. **Map to source**: cite exact `file:symbol:line` responsible for allocating, blocking, or spinning.

## Mode B: Offline Trace / Artifact Forensics

Use when a `.cpuprofile`, `.heapsnapshot`, `.json.gz` trace, or spindump already exists:

1. **Identify the format**: treat the existing capture as a fixed dataset (do not re-run unless asked).
2. **Make it queryable in a fresh-context subagent**: load raw samples, frames, or nodes into SQLite or query via a small script before drawing conclusions.
3. **Narrow to the cause**: walk top self/total frames to the hot call tree, follow heap retainer chains to GC roots, or identify blocked/on-CPU threads and wait reasons.
4. **Attribute to source**: resolve frames to `file:symbol:line` using the artifact's symbols; if symbols are missing, state that plainly instead of guessing.
5. **Confirm paired captures**: if before/after captures exist, diff them to confirm; otherwise label the finding as the strongest hypothesis the artifact supports.

## Handoff

Report artifact paths, reduced finding, mechanism proof, and exact `file:symbol:line`, then hand off to `Bug Fix` or `Performance`.
