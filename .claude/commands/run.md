---
description: Run one task end to end — build, QA, review, fix loop — up to PR handoff
argument-hint: <task id, e.g. T-012>
---
Task: $ARGUMENTS

Follow `.claude/docs/workflow.md`. **One task only.** Stop and report when done.

1. **Prepare.** Load the task from `.claude/state/tasks.md` (and its plan if one exists).
   If it has no acceptance criteria, stop and suggest `/plan`.
   Check `git status` is clean. Pick the branch: existing one for this task, or a new
   `<type>/t<id>-<slug>` from up-to-date `main`.
   Record the **baseline** (type-check, lint, test counts) in `state/tasks.md` under the task.
   Move the task to "In progress".
2. **Build.** Spawn `developer` with the task brief, acceptance criteria, branch, and baseline.
   BLOCKED → show me why and stop.
3. **Verify.** Spawn `qa-verifier` with task, branch, baseline, and the developer's report.
   FAIL → send the exact QA output to `developer`, then verify again.
4. **Review.** On QA PASS spawn `reviewer` (and `security-auditor` if the task touches auth,
   permissions, payments, user data, uploads, secrets, or dependencies).
   CHANGES REQUESTED → send blocking findings to `developer`, then back to step 3.
5. **Loop limit.** Max **3** fix rounds across steps 3–4. Still failing → stop and escalate
   to me with the latest QA/review output.
6. **Report.** On QA PASS + APPROVE, show me a short report: what changed, commits,
   verification results vs baseline, acceptance criteria, deviations, follow-ups.
   Then ask: **"Push `<branch>` and open a PR to `main`?"**
7. **Only on my explicit yes:** `git push -u origin <branch>` and `gh pr create --base main`.
   Confirm the push/PR result before saying it's done.
8. Move the task to "In review (PR #)" in `state/tasks.md`, add follow-ups as new tasks,
   and **stop**. After I confirm the merge, mark it Done.
