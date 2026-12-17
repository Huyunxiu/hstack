# Performance & Hillclimb Discipline

Tie every claim and change to a real measurement. Never claim a speedup from reading source.

1. **Ground workload and freeze the harness**: select a realistic workload reproducing the user complaint (data size, history, concurrency). Build one repeatable measurement command reporting error count, work count, and sampled median + range. Prove sensitivity by contrasting easy vs target workloads, vet it against `/audit-tests`'s 7-point benchmark checklist (production config, correctness check, timed work inside window), then **freeze** the harness before optimizing.
2. **Try the 7 performance mantras in order (cheapest first; stop once the target is met)**:
   1. Don't do it (eliminate work with no consumer).
   2. Do it, but don't do it again (cache, memoize, reuse).
   3. Do it less (batch, coalesce, reduce frequency).
   4. Do it later (defer off critical path or lazy-load).
   5. Do it when they're not looking (precompute, warm up, background).
   6. Do it concurrently (parallelize independent work).
   7. Do it cheaper (algorithmic or low-level optimization last).
3. **Iterative Hillclimb discipline (one hypothesis, keep or revert)**: for sustained target-driven optimization, test one profiling-grounded hypothesis per iteration against the frozen harness plus the regression gate. Keep and commit only when the gain clears noise and all tests stay green; otherwise **revert in full** (never stack tweaks that "might help"). Log each attempt in the Decision Trail (`hypothesis | before | after | delta | verdict`).
4. **Push past plateaus without sacrificing correctness**: after consecutive rejects, pivot up the 7 mantras or re-profile the new limiter. Correctness and simplicity outrank the number: revert any win that breaks behavior, and keep any simplification that holds the number.
5. **Gate handoff**: satisfy all 7 benchmark validity checks in `/audit-tests` and confirm end-to-end user-path impact in `/accept`. Report baseline, post-fix median + range, percent delta, and artifact paths.
