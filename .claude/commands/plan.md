---
description: Turn a goal into approved tasks — grill the design, then break it into tasks with seams
argument-hint: <goal, e.g. add login with email and password>
---
Goal: $ARGUMENTS

1. **Grill (main session).** If the goal is unclear, has open design choices, or touches
   architecture, use the `grilling` skill (`.claude/skills/grilling/SKILL.md`) now, here in the
   main session — it needs to talk to me. Look up facts yourself; put only decisions to me.
   Continue until the frontier is empty and I confirm we agree. If the goal is already clear
   and small, say so and skip this step.
2. **Plan.** Spawn the `architect` agent with the goal plus the agreed decisions from step 1.
   It returns thin end-to-end tasks, each with acceptance criteria and **proposed test seams**.
3. **Approve.** Show me the tasks (ID, title, acceptance, seams, order, dependencies), anything
   needing approval (dependencies, schema changes, deletions, irreversible steps), and open
   questions. I approve, edit, or reject — the seams too, because the developer tests only at
   approved seams.
4. **Save.** On my approval, write the tasks into `.claude/state/tasks.md` under "Next up"
   (with **Seams:** on each task) and set "Current goal".
5. **Decisions.** For each real decision from grilling or the plan, draft a `docs/decisions.md`
   entry and show it to me before adding it.
6. Ask whether to start the first task with `/run <task>`.
