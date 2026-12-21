# .claude Template — How to Use It

A reusable setup that turns Claude Code into a small dev team: a project manager (the
main session) plus specialist agents that plan, build, verify, and review your code —
one task at a time, with you approving the important steps.

---

## Contents
1. [Quick start](#1-quick-start)
2. [Setup — once per project](#2-setup--once-per-project)
3. [Daily workflow](#3-daily-workflow)
4. [Walkthrough example](#4-walkthrough-example)
5. [How it works](#5-how-it-works)
6. [What's in the folder](#6-whats-in-the-folder)
7. [Commands](#7-commands)
8. [Agents](#8-agents)
9. [Skills](#9-skills)
10. [Rules that keep it safe](#10-rules-that-keep-it-safe)
11. [Customizing](#11-customizing)
12. [Troubleshooting](#12-troubleshooting)
13. [Credits](#13-credits)

---

## 1. Quick start

```bash
cp -r ~/Documents/claude-template/.claude  ~/path/to/your-project/
cd ~/path/to/your-project
claude
```
Then, inside Claude Code:
```
/start                          ← where are we?
/plan <what you want to build>  ← break it into tasks
/run T-001                      ← build + check + review one task
/handoff                        ← end of the day
```

---

## 2. Setup — once per project

### Step 1 — Copy the folder
Put `.claude/` in the **root** of your project (next to `package.json`, `.git`, etc.).

### Step 2 — Fill the docs
The agents are only as good as the facts they're given. Either fill the files yourself,
or let Claude draft them from your code. Start `claude` in the project and paste:

> Read this repo and fill in `.claude/docs/facts.md`, `structure.md`, `code-standards.md`,
> `architecture.md`, and the Quick reference in `.claude/CLAUDE.md`. Only write what you
> can verify from the code; mark anything else UNVERIFIED and ask me.

### Step 3 — Review what it wrote
Check **`facts.md`** carefully — every agent trusts it. Fix anything wrong.
Then search for leftover placeholders:
```bash
grep -rn "{{" .claude/
```

### Step 4 — Adjust permissions
Open `.claude/settings.json`. The defaults assume an npm project. Change the
`npm run …` commands to your project's commands (e.g. `pytest`, `cargo test`).

### Step 5 — Delete what you don't need
- No UI? Delete `docs/design.md` and its row in `CLAUDE.md`.

### Step 6 — Commit it
```bash
git add .claude && git commit -m "chore: add .claude agent setup"
```
Now teammates and future sessions all share the same rules.

---

## 3. Daily workflow

```
/start  →  /plan <goal>  →  /run T-001  →  "yes" to PR  →  you merge  →  /run T-002  →  …  →  /handoff
```

| # | You type | What Claude does | Waits for you? |
|---|---|---|---|
| 1 | `/start` | Reads the last handoff and the task list, checks git, suggests next step | ✅ confirm today's goal |
| 2 | `/plan <goal>` | Grills you on open design questions (if any), then the architect splits the goal into tasks with "done when…" criteria and test seams | ✅ answer questions, approve tasks + seams |
| 3 | `/run T-001` | Builds → verifies → reviews → fixes, automatically | ✅ "Push and open PR?" |
| 4 | `yes` | Pushes the branch and opens a PR | — |
| 5 | *(you)* | Review and merge the PR on GitHub, then tell Claude "merged" | — |
| 6 | `/run T-002` | Next task from the same plan | ✅ same as step 3 |
| 7 | `/handoff` | Writes exactly where you stopped, for next time | — |

**You don't plan every task.** One `/plan` produces several tasks; you `/run` them one by one.
Plan again only for a new feature or goal.

**Any time:** `/status` for a 10-line summary, `/review` to review uncommitted changes.

---

## 4. Walkthrough example

```
You:    /start
Claude: Last session finished T-004 (profile page). Tests: 42 passing.
        Nothing in progress. Next up: none planned. What's today's goal?

You:    /plan add login with email and password
Claude: (grilling — round 1)
        ❓ Q1 Sessions: JWT in an httpOnly cookie or server sessions?   ➡️ httpOnly cookie
        ❓ Q2 Lockout after failed attempts?                           ➡️ yes, 5 tries / 15 min
You:    yes to both
Claude: (round 2 — questions that depended on Q1) … frontier empty. Agreed?
You:    agreed
Claude: (architect agent plans — thin end-to-end slices)
        T-005  Login works end to end (API + form + test)
               done when: valid creds → dashboard; bad creds → error shown
               seams: POST /login · LoginForm rendered output
        T-006  Lockout after 5 failures
               seams: POST /login
        T-007  Protect /dashboard route
               seams: route guard → redirect
        Needs your approval: add dependency `bcrypt`. Approve tasks, seams, and bcrypt?

You:    yes, approved
Claude: Saved to state/tasks.md. Start with /run T-005?

You:    /run T-005
Claude: Baseline: typecheck ✓ lint ✓ tests 42.
        developer → done. qa-verifier → FAIL (1 test failing).
        developer fixes → qa-verifier → PASS (45 tests, +3 explained).
        reviewer + security-auditor → APPROVE.
        Push feat/t005-login-api and open a PR to main?

You:    yes
Claude: PR #31 opened. T-005 → In review. Stopping.

        (you merge PR #31 on GitHub)

You:    merged. /run T-006
        …
You:    /handoff
Claude: Handoff written. T-005, T-006 done; T-007 next.
```

---

## 5. How it works

### Flows

Legend: `⏸` = Claude stops and waits for you · `[agent]` = a subagent does this step ·
everything else is the main session.

#### The big picture — one session

```
/start ──► /plan <goal> ──► /run T-001 ──► merge PR ──► /run T-002 ──► … ──► /handoff
  ⏸            ⏸               ⏸                           ⏸                    │
confirm     approve         push/PR?                     push/PR?               ▼
 goal        tasks                                                    (bad session? /retro)
```

#### `/start` — where are we?

```
/start
  │
  ├─ read  state/handoff.md, state/tasks.md, docs/facts.md
  ├─ run   git status · git branch · git log · gh pr list
  ├─ compare git/PRs with state/ ── mismatch? → list it (never silently "fix" docs/)
  ├─ report: last session · in progress · blockers · suggested next step
  └─ ⏸ "What's today's goal?"
```

#### `/plan <goal>` — from idea to approved tasks

```
/plan add login with email and password
  │
  ├─ 1. Is the goal clear and small?
  │       yes ─────────────────────────────────────────────┐
  │       no  → GRILLING (skill, main session)              │
  │              ┌─► ask every question answerable now,     │
  │              │   each with a recommended answer         │
  │              │   (facts: Claude looks them up itself)   │
  │              │ ⏸ you answer                             │
  │              └── more open questions? ── yes ──┘        │
  │                          │ no                           │
  │                          ⏸ "Agreed?"                    │
  │                          ▼                              │
  ├─ 2. [architect] ◄───────────────────────────────────────┘
  │        • thin end-to-end tasks (each works on its own)
  │        • acceptance criteria ("done when…")
  │        • proposed test seams per task
  │        • risks, things needing approval (deps, schema, deletions)
  │
  ├─ 3. ⏸ you approve / edit tasks AND seams
  ├─ 4. save to state/tasks.md · draft decisions.md entries ⏸ approve
  └─ 5. "Start with /run T-001?"
```

#### `/run <task>` — build one task until it's right

```
/run T-001
  │
  ├─ 1. checks: task has acceptance + seams? git clean?
  │      record BASELINE (typecheck · lint · test counts) → state/tasks.md
  │      create branch  feat/t001-<slug>
  │
  ├─ 2. [developer]  test-first at the approved seams (tdd skill)
  │       red test → code → green → repeat · commits · never pushes
  │       BLOCKED? ──► ⏸ tells you why, stops
  │
  ├─ 3. [qa-verifier]  reruns typecheck · lint · tests · diff check
  │       compares with baseline · checks every acceptance criterion
  │       FAIL ──────────────────────────────────────────┐
  │                                                      │
  ├─ 4. [reviewer] (+ [security-auditor] if sensitive)   │
  │       plan compliance + code quality + test quality  │
  │       CHANGES REQUESTED ─────────────────────────────┤
  │                                                      ▼
  │                      [developer] fixes ──► back to step 3
  │                      ── automatic, max 3 rounds ──
  │                      round 4 → ⏸ stops, shows you the last report
  │
  ├─ 5. QA PASS + APPROVE → short report
  │      ⏸ "Push feat/t001-… and open a PR to main?"
  │
  ├─ 6. yes → git push · gh pr create · confirm it worked
  └─ 7. task → "In review (PR #)" · follow-ups added as new tasks · STOP
```

- **The fix loop (steps 3–4) is automatic.** Building, checking, reviewing, and fixing
  happen without you, up to 3 rounds.
- **Task to task is manual on purpose.** You check each finished piece before the next
  one builds on top of it. One task = one branch = one PR you can actually review.
- **It does not build a whole product unattended.** You stay in charge between tasks.

#### After the PR

```
you review + merge the PR on GitHub
  │
  └─ tell Claude "merged" (or run /status)
        ├─ task → Done in state/tasks.md
        ├─ docs changed? → [docs-writer] syncs architecture.md / structure.md
        └─ next: /run T-002
```

#### Fixing a bug (just describe it)

```
"login fails when the email has uppercase letters"
  │
  ├─ [tester]    write a test that FAILS because of the bug
  ├─ [debugger]  find the root cause, with evidence   (if not obvious)
  ├─ [developer] smallest fix → the failing test now passes
  ├─ [qa-verifier] → [reviewer]   (same loop as /run)
  └─ ⏸ "Push and open PR?"
```

#### `/review` — review changes outside `/run`

```
/review [scope]
  ├─ [reviewer] on git diff (+ untracked files)
  ├─ show verdict + must-fix list
  ├─ ⏸ "Send the must-fixes to the developer?"
  └─ "docs to update" → added as tasks
```

#### `/status` — quick check

```
/status
  ├─ read state/tasks.md · git status · branches · gh pr list
  ├─ PR merged/closed but tasks.md not updated? → update it
  └─ ≤10 lines: in progress · waiting on you · blocked · next
```

#### `/handoff` — end of session

```
/handoff
  ├─ state/tasks.md   → move done tasks, add follow-ups and open questions
  ├─ state/handoff.md → rewrite: what got done · exact stopping point · next steps · gotchas
  ├─ new stable fact?   → ⏸ propose for docs/facts.md
  ├─ decision made?     → make sure it's in docs/decisions.md
  ├─ git status → warn about uncommitted work
  └─ rough session? → suggest /retro
```

#### `/retro` — improve the setup itself

```
/retro
  ├─ read handoff gotchas · blocked tasks · fix rounds · the session
  ├─ look for: missing checks · unclear rules · agents that missed steps ·
  │            bloated CLAUDE.md · slow file-finding · missing info
  ├─ ⏸ ranked list of fixes, each with the exact file and change
  └─ you approve → Claude edits code-standards / agents / commands / checks
```

#### `/grilling` — stress-test any idea

```
/grilling should we switch from REST to GraphQL?
  └─ same question rounds as in /plan, but stops at "agreed" — no tasks created
```

### The main session is the project manager
You talk to the main Claude session. It reads the plan, hands each job to the right
agent, passes their reports along, and keeps `state/` up to date. Agents never talk
to each other directly and can't start other agents.

### Why the work can be trusted
- **Baseline:** test counts are recorded *before* a task. Any change after must be
  explained by the diff — tests can't silently disappear.
- **Independent QA:** `qa-verifier` doesn't trust the developer's report; it reruns everything.
- **Fresh-eyes review:** the reviewer didn't write the code and is read-only.
- **Fixed report formats:** every agent reports in the same structure, so nothing gets lost
  when the main session passes results along.

### Memory between sessions
Claude doesn't remember past sessions. The files do:
- `state/handoff.md` — where you stopped (written by `/handoff`, read by `/start`)
- `state/tasks.md` — every task, its branch, baseline, and status
- `docs/decisions.md` — why things are the way they are

### One fact, one place
Every kind of information has exactly one home (see the map in `CLAUDE.md`).
Other files link to it instead of copying it, so nothing goes out of date in two places.
When sources conflict, `CLAUDE.md` says which wins — and the agent asks you rather than guessing.

---

## 6. What's in the folder

```
.claude/
├── CLAUDE.md            ← entry point, loaded automatically every session (keep short)
├── README.md            ← this guide (for humans)
├── settings.json        ← what Claude may run: allow / ask first / never
│
├── docs/                ← RULES & TRUTH — stable; changes need your approval
│   ├── facts.md         ← ground truth: stack, envs, constraints, glossary
│   ├── decisions.md     ← append-only log of why we chose things
│   ├── architecture.md  ← components, data flow, boundaries
│   ├── structure.md     ← where files go, naming
│   ├── code-standards.md← how code must be written (MUST / SHOULD)
│   ├── design.md        ← UI/UX: tokens, components, accessibility (delete if no UI)
│   └── workflow.md      ← the process, agent roster, definition of done, git rules
│
├── state/               ← PROGRESS — updated every session by Claude
│   ├── tasks.md         ← goal, in progress, in review, next, blocked, done
│   └── handoff.md       ← where the last session stopped
│
├── agents/              ← the team
│   ├── architect.md  developer.md  tester.md  qa-verifier.md
│   └── reviewer.md   security-auditor.md  debugger.md  docs-writer.md
│
├── skills/              ← how-to guides agents follow (adapted from mattpocock/skills)
│   ├── grilling/        ← design interview, start of /plan
│   ├── tdd/             ← test-first at agreed seams (+ tests.md, mocking.md)
│   ├── retro/           ← improve this setup after a session
│   ├── writing-for-agents/ ← how to write CLAUDE.md, agents, skills
│   └── THIRD-PARTY-NOTICES.md ← license + credit
│
└── commands/            ← slash commands
    ├── start.md  status.md  plan.md  run.md  review.md  handoff.md
```

**`docs/` vs `state/`:** `docs/` is *how things are and must be* — Claude proposes changes,
you approve. `state/` is *what's happening now* — Claude updates it freely.

---

## 7. Commands

| Command | Use it when | Result |
|---|---|---|
| `/start [focus]` | Beginning of every session | Status report + suggested next step; waits for your go |
| `/plan <goal>` | Starting a new feature/goal | Tasks with acceptance criteria in `state/tasks.md` |
| `/run <task>` | Building one planned task | Built, verified, reviewed branch → asks to push/PR |
| `/status` | Any time | ≤10 lines: in flight, waiting on you, blocked, next |
| `/review [scope]` | Reviewing changes outside `/run` | Reviewer verdict + must-fix list |
| `/handoff [notes]` | End of every session | Updated `tasks.md` + `handoff.md` |
| `/grilling` | Any time you want an idea stress-tested | Rounds of questions until the design is settled |
| `/retro` | After a session that went badly | Ranked list of fixes to this setup (you approve each) |

You can also just talk normally — "fix the typo in the header" works without any command.
Small, obvious fixes don't need the full pipeline.

---

## 8. Agents

| Agent | Job | Edits files? | Used in |
|---|---|---|---|
| `architect` | Senior engineer: designs the approach, splits work into tasks | No | `/plan` |
| `developer` | Implements one task with tests, commits (never pushes) | Yes | `/run` |
| `qa-verifier` | Reruns all checks vs baseline, verifies each criterion — PASS/FAIL | No | `/run` |
| `reviewer` | Plan compliance + code quality — APPROVE/CHANGES REQUESTED | No | `/run`, `/review` |
| `security-auditor` | Finds vulnerabilities in auth, data, secrets, dependencies | No | `/run` (sensitive tasks) |
| `tester` | Writes new tests, reproduces bugs with a failing test | Tests only | bugs, coverage |
| `debugger` | Finds the root cause of a failure with evidence | Temporary debug only | bugs |
| `docs-writer` | Keeps docs in sync with the code | Docs only | after features land |

**Pipelines** (from `docs/workflow.md`):
- **Feature:** architect → developer → qa-verifier → reviewer (+ security) → docs-writer
- **Bug:** tester (failing test) → debugger → developer → qa-verifier → reviewer
- **Small change:** developer → qa-verifier → reviewer

You can call any agent directly: *"use the debugger agent on this error: …"*

---

## 9. Skills

Agents are **who** does the work. Skills are **how** to do a kind of work well — reusable
guides an agent reads before it starts. They live in `skills/`, one folder each.

| Skill | What it does | Used by | When |
|---|---|---|---|
| `grilling` | Interviews you in rounds: asks every question that can be answered *now*, each with a recommended answer; looks facts up itself and only asks you for decisions | Main session | Start of `/plan` when the goal is unclear; `/grilling` any time |
| `tdd` | Test-first: one failing test → just enough code → repeat, only at agreed seams; lists the test anti-patterns to avoid | developer, tester, reviewer | Every task in `/run` |
| `retro` | Reviews a session and proposes fixes to the setup: missing checks, unclear rules, agents that missed steps | Main session | `/retro` after a rough session |
| `writing-for-agents` | Style guide for files agents read (CLAUDE.md, agents, skills) | Main session, retro | Whenever you edit `.claude/` |

**A seam** is a public interface where a test checks behavior from the outside — an API
endpoint, a component's rendered output, a function's return value. Tests at seams survive
refactors; tests of internals break every time the code is reorganized.

### Optional skills (not included)
From the same source, add per project if needed: `codebase-design` (vocabulary for module
design — `tdd` uses it when installed) and `improve-codebase-architecture` (scans for refactor
opportunities). Others (`code-review`, `implement`, `to-spec`, `to-tickets`, `domain-modeling`,
`grill-with-docs`) are left out on purpose: they duplicate the agents/commands here or write
to their own files instead of `docs/` and `state/`.

---

## 10. Rules that keep it safe

Claude will **never**, without your explicit yes:
- push, open a PR, or merge
- add a dependency, change the database schema, or run migrations
- change the rules in `docs/` (facts, standards, design, workflow)
- delete files as part of a plan

And `settings.json` **blocks outright**: force-push, `git reset --hard`, `git clean`,
merging PRs, `rm -rf`, and reading `.env` files.

When facts are missing or two files disagree, Claude **stops and asks** instead of guessing.

---

## 11. Customizing

- **New agent** (e.g. `devops`, `data`, `frontend-dev`): copy `agents/reviewer.md`, change
  `name`, `description`, `tools`, and the job. The `description` decides when it gets used.
- **Model / effort per agent:** edit the `model:` (`opus`, `sonnet`, `haiku`) and `effort:`
  (`low`, `medium`, `high`) lines in each agent's header.
- **Project-specific doc** (e.g. `api.md`, `deployment.md`): add it to `docs/` and add a row
  to the map in `CLAUDE.md`.
- **Repo also has `AGENTS.md`** (for other AI tools): keep commands/conventions there and
  let `CLAUDE.md` point to it — don't copy facts into both.
- **New skill:** add `skills/<name>/SKILL.md` with `name` and `description` frontmatter. Use
  `/writing-for-agents` for guidance. Point it at this template's files, not its own copies.
- **Personal settings** you don't want to share: put them in `.claude/settings.local.json`
  (add it to `.gitignore`).

---

## 12. Troubleshooting

| Problem | Fix |
|---|---|
| A command does nothing or does something else | It may clash with a built-in Claude Code command (e.g. `/status`, `/review`). Rename the file, e.g. `commands/pm-status.md` → `/pm-status`. |
| Agents make wrong assumptions | `docs/facts.md` is incomplete. Fill it and mark guesses `UNVERIFIED`. |
| Developer stops with "baseline mismatch" | Tests were already failing before the task. Fix or record the real baseline, then `/run` again. |
| `/run` stops after 3 rounds | QA/review keeps failing. Read the last report — the task may be too big (split it) or unclear (rewrite its criteria). |
| Claude keeps asking permission for a safe command | Add it to `allow` in `settings.json`. |
| Next session doesn't know what happened | You skipped `/handoff`. Run `/start` and tell it what changed. |
| Docs out of date with the code | Ask: *"use the docs-writer agent to sync docs with the code."* |
| Developer reports BLOCKED: "no seams" | The task changes behavior but has no approved seams. Add **Seams:** to the task in `state/tasks.md` (or re-run `/plan`). |
| `/plan` asks too many questions | Say "skip grilling" for small, clear goals. |

---

## 13. Credits

The skills `grilling`, `tdd`, `retro`, and `writing-for-agents` are adapted from
**[mattpocock/skills](https://github.com/mattpocock/skills)** by Matt Pocock, MIT License
(upstream commit `0cf239c`):

- grilling — https://github.com/mattpocock/skills/tree/0cf239c83ccd814b53e8d526dd7bef0e9a49aca3/skills/productivity/grilling
- tdd — https://github.com/mattpocock/skills/tree/0cf239c83ccd814b53e8d526dd7bef0e9a49aca3/skills/engineering/tdd
- retro — https://github.com/mattpocock/skills/tree/0cf239c83ccd814b53e8d526dd7bef0e9a49aca3/skills/engineering/retro
- writing-for-agents — https://github.com/mattpocock/skills/tree/0cf239c83ccd814b53e8d526dd7bef0e9a49aca3/skills/productivity/writing-for-agents

Each skill's `SKILL.md` names its source and lists what was changed for this template.
The full license is in `skills/THIRD-PARTY-NOTICES.md`.

The independent QA step, baseline counts, and two-axis review were adapted from the
TvNa-Prototype project's `.claude` setup.
