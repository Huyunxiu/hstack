# Visual Parity Discipline

Pixel-exact UI equivalence. The baseline is the spec; verify via automated image diff, never by eyeballing screenshots.

1. **Freeze the baseline harness first (blocking prerequisite)**: build or run a visual regression harness capturing screenshots of every target component across all interactive and visual states before editing code. No baseline, no parity claim.
2. **Anti-shortcut clauses (hard rules)**: never modify the harness, tamper with baseline images, relax diff thresholds, or restructure components just to pass a diff. If a baseline looks wrong, pause and ask the user instead of editing it.
3. **Migrate one unit at a time**: migrate shared primitives first as a blocking phase, then migrate components one at a time (or parallelize disjoint components in isolated worktrees).
4. **Verify via image diff on the real surface**: run automated pixel/image diff against the baseline for each migrated component and state. Any nonzero diff is a failure: inspect the pixel delta, fix the root cause, and re-run until the diff is zero (or pause at `2/2` if blocked by a genuine spec or rendering difference).
5. **Report**: migrated components, per-component diff results, baseline harness and artifact paths, and remaining scope.
