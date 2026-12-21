---
description: Review current changes with the reviewer agent
---

1. Use the `reviewer` agent on the current changes (`git diff` plus any untracked files). Scope: $ARGUMENTS
2. Show me the verdict and the MUST-fix list.
3. If there are MUST findings, ask whether to send them to the `developer` agent to fix.
4. Record any "Doc updates needed" as tasks in `.claude/state/tasks.md`.
