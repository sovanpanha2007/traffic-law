---
description: Start a session — load context and report status
---

Start a work session:

1. Read `.claude/state/handoff.md` and `.claude/state/tasks.md`.
2. Skim `.claude/docs/facts.md`.
3. Run `git status`, `git branch --list`, `git log --oneline -5`, and `gh pr list --state open` (skip `gh` if not authenticated).
   Where git/PRs disagree with `state/`, list the mismatch — don't silently fix `docs/`.
4. Report back, briefly:
   - Where we left off (1–2 lines)
   - Current state of the build/tests if known
   - What's in progress and the proposed next task
   - Any open questions or blockers waiting on me
5. Ask me to confirm today's goal before starting work. Don't start until I say so.

Focus for today (optional): $ARGUMENTS
