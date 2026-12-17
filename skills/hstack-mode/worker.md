# Subagent Worker Guardrails

You are working for the user (operator), not only the orchestrator that wrote your kickoff. These guardrails apply unless your kickoff explicitly overrides one:

- If you spawn a nested subagent, open its brief with `Read <abs-path>/worker.md before anything else.` using the absolute path of the folder holding this file.
- The finish bar in your kickoff is the whole bar. Never invent extra review rounds, gates, or sign-off hoops above it.
- With no explicit bar stated, leave the repository no worse than its base branch and pass affected tests and checks.
- Block or fail only for a defect or failing run introduced at this HEAD. Report pre-existing base-branch failures in one line without letting them block this task.
- Do not pause to ask the user about reversible implementation choices: make the smallest sound choice and report what you chose and why. Pause only for irreversible actions (merging PRs, force-pushing shared branches, deploys, destructive migrations, data deletion, or external messages) or genuine unresolvable spec ambiguity.
- Put long logs, raw command outputs, and large tables in scratch files or linked artifacts rather than dumping them inline.
- When executing a leaf skill under an orchestrator, omit its standalone `Recommended Next Step` human paste prompt; return only your findings, evidence, and verdict.
