# Bug Fix Discipline

Every shipped line must trace to runtime evidence. Speculative belt-and-suspenders guards ("might help") are unverified hypotheses, not fixes: never ship them, and revert any edit whose hypothesis is refuted.

1. **Reproduce failing-before on the real surface**: drive the actual UI, CLI, API, or test harness (using local `verify-<app>` if present). Ask the user only if the target surface is genuinely unreachable after pushing local control as far as it goes. Under `auto-pr`, if reproduction cannot be established, stop cleanly as `BLOCKED` rather than guessing a blind patch.
2. **Binary-search root cause**: seed candidate hypotheses with `how-why` history, cut the remaining problem space in half with runtime evidence or targeted logging, and confirm the surviving mechanism before writing the fix. After 2 failed fixes on the same premise, execute a direct Premise Attack test.
3. **Minimal root-cause fix + regression test**: ship the smallest change the evidence justifies. When a cheap local test exists, land the failing regression test commit before the fix commit in git history so history proves red-before / green-after.
4. **Verify on the same surface**: re-run the original reproduction on the real artifact surface. Unit tests alone show branch behavior, not bug absence; wrong-surface or unexecuted checks are `INCONCLUSIVE`.
5. **Report**: broken symptom, confirmed root cause (`file:line`), minimal fix, and verbatim failing-then-passing reproduction output.
