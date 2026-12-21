---
description: End a session — write the handoff and update tasks
---

Close out this session:

1. Update `.claude/state/tasks.md`: move finished tasks to Done (with date), update In progress, add any new follow-ups or open questions.
2. Overwrite `.claude/state/handoff.md` using its template. Write it for a fresh agent with no memory: exact files, branch, commands, and the very next concrete step.
3. If we learned a stable fact this session, propose adding it to `docs/facts.md` (show me, don't just write it).
4. If we made a decision, make sure it's in `docs/decisions.md`.
5. Run `git status` and tell me about any uncommitted work.
6. If this session hit a BLOCKED task, a 3-round limit, or the same mistake twice, suggest
   running `/retro` to improve the setup.

Extra notes from me: $ARGUMENTS
