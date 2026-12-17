# Custom Workflow (Unmatched Large or Composite Tasks)

When a large, cross-cutting, or composite task fits none of the 7 named recipes, design the workflow itself before touching product code.

1. **Frame falsifiable done and rigor**: define a checkable end-to-end pass/fail predicate, quantify rough units and blockers surfaced by `how-why` or codebase grounding, and bias rigor high on one-way doors and wide blast radius.
2. **Design riskiest-first phases and build the baseline harness first**: decompose into atomic, independently landable units ordered with the riskiest unknowns first. Build the verification harness and capture the pre-change baseline before feature or migration edits so every check reads old vs new. Present the phase list at Plan Gate before long execution (or record it in the Decision Trail under `auto` / `auto-pr`).
3. **Run each unit as an experiment**: state the hypothesis, apply the smallest change, verify against the real artifact (never a self-report), keep and commit only if it advances with tests green, and revert in full if it does not. Pair delegated workers with an independent fresh-context verifier; parallelize only disjoint seams in isolated worktrees.
4. **Keep an auditable Decision Trail**: log each unit's hypothesis, change, evidence pointer, and verdict (`VERIFIED` / `NOT VERIFIED` / `INCONCLUSIVE`) as it lands rather than reconstructing it at the end.
5. **Full end-to-end verification**: after all units land, verify the whole product against the Phase 1 predicate through `Clean -> Review -> Audit -> Accept -> Wrap Up`, and turn recurring corrections into lint rules, tests, or scripts via `/retro`.
