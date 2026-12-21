---
description: Short status — tasks in flight, waiting on me, blocked, next
---
Read `.claude/state/tasks.md`. Run `git status -sb`, `git branch --list`, and
`gh pr list --state all --limit 15` (skip `gh` if not authenticated).

Reconcile: if a PR merged or closed but `tasks.md` doesn't show it, list the proposed
update and apply it to `state/tasks.md` (state files are yours to update).

Reply in ≤10 lines: in flight · waiting on my review · blocked and why · recommended next action.
