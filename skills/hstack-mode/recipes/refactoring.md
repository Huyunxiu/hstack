# Refactoring Discipline

Structure changes; observable behavior does not. If cleanup reveals a real bug or missing feature, split it out and land the structural refactor against the pinned contract first.

1. **Pin observable behavior first**: add a characterization test, golden snapshot, or equivalence script capturing current behavior before moving any structure. **Typecheck and lint are not a pin.**
2. **Target simpler domain structure**: keep boring, clear local code as-is. The reshape must delete branches, eliminate invalid states, or clarify module boundaries rather than add indirection.
3. **Subtract before you add**: delete dead code, collapse one-caller wrappers, drop redundant guards, and remove orphan references before introducing the new shape. Revert speculative cleanups that only "might help".
4. **Migrate callers and delete legacy APIs in one wave**: keep zero compatibility shims and zero parallel old-and-new internal paths. Spot-check renames across strings, configs, tests, and docs where symbol search misses references.
5. **Prove equivalence and lower reader load**: prove unchanged behavior on the real artifact (old-vs-new output diff, recorded baseline replay, or live smoke run via `accept`). Confirm the diff lowers reader load; if it does not, revert it.
6. **Ordered verifiable commits**: sequence into small behavior-preserving units (subtraction -> reshape -> follow-on cleanup), keeping the pin green after each unit.
