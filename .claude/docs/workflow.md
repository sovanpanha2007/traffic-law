# Workflow

> How work moves from idea to done. The main agent (you, in the session) acts as
> **project manager / orchestrator**: it plans, delegates to subagents in `agents/`,
> and owns `state/`. Subagents do focused work and report back — they don't
> delegate further.

## The loop
```
1. START    → /start      — read handoff + tasks, reconcile with git, confirm today's goal
2. PLAN     → /plan <goal> — grilling interview (if unclear) → architect → tasks with acceptance + seams
3. RUN      → /run <task>  — one task end to end:
               baseline → developer → qa-verifier → reviewer (+ security-auditor)
               ↑______ fix loop, max 3 rounds, then escalate to user ______|
4. PR       → push + open PR **only after the user says yes**
5. DONE     → after merge: mark Done, add follow-ups, docs-writer if docs changed
6. HANDOFF  → /handoff    — before the session ends
7. RETRO    → /retro      — after a rough session: improve the setup itself
```
`/status` any time for a short summary.

## Baseline (every task)
Before a task starts, record type-check / lint / test results and counts under the task in
`state/tasks.md`. The developer stops if its starting results don't match. QA compares
the final results to it — every difference must be explained by the diff.

## Git protocol
- One task = one branch: `<type>/t<id>-<slug>` from up-to-date `main`.
- Small logical commits mentioning the task. Subagents **commit but never push**.
- Push and PR creation need the user's explicit yes, every time.
- Never force-push, hard-reset, `git clean`, or merge PRs (blocked in `settings.json`).

## Agent roster
| Agent | Role | Writes code? | Model |
|---|---|---|---|
| `architect` | Senior: plans, designs, breaks down tasks | No (read-only) | opus |
| `developer` | Implements one task + its tests | Yes | sonnet |
| `tester` | Writes tests, reproduces bugs | Tests only | sonnet |
| `qa-verifier` | Independently reruns all checks vs baseline, verifies criteria | No (read-only) | sonnet |
| `reviewer` | Two-axis review: plan compliance + code quality | No (read-only) | opus |
| `security-auditor` | Finds vulnerabilities | No (read-only) | opus |
| `debugger` | Finds root cause of failures | Temporary debug only | opus |
| `docs-writer` | Keeps docs in sync with code | Docs only | sonnet |

## When to use which agent
| Situation | Agent(s) |
|---|---|
| New feature, unclear approach, touches architecture | `architect` → `developer` |
| Clear, scoped task | `developer` |
| Need new tests / coverage | `tester` |
| Developer reports DONE | `qa-verifier` (always, before review) |
| Bug reported | `tester` (failing test) → `debugger` if cause unclear → `developer` |
| Something broken, cause unknown | `debugger` → `developer` |
| Code is written, needs checking | `reviewer` |
| Touches auth, payments, user data, uploads, secrets, deps | `reviewer` + `security-auditor` |
| Reviewer flagged "docs to update" / feature landed | `docs-writer` |
| Small fix (< ~20 lines, obvious) | Main agent directly, still run tests |

## Standard pipelines
- **Feature:** architect → developer → qa-verifier → reviewer (+ security-auditor) → docs-writer
- **Bug:** tester (failing test) → debugger → developer → qa-verifier → reviewer
- **Small change:** developer → qa-verifier → reviewer

## Skills (in `.claude/skills/`)
| Skill | Used by | When |
|---|---|---|
| `grilling` | main session | Start of `/plan` when the goal is unclear; or `/grilling` any time |
| `tdd` | developer, tester, reviewer | Every task: test-first at approved seams |
| `retro` | main session | `/retro` after a session that went badly |
| `writing-for-agents` | main session, retro | Whenever editing `.claude/` files |

## Work levels
Milestone (release) → Sprint (time box + sprint goal) → Epic (`epic` label, goal + story list, no points)
→ User story (sub-issue of the epic) → Tasks (checklist inside the story, 30–60 min each).

## Definition of Ready (a story can start when)
- Written as "As a ___, I want ___, so that ___", and is a vertical slice (screen + logic + data).
- Acceptance criteria as **Given / When / Then**, covering input, output, and the empty / error case.
- Story points set by both of us (Fibonacci 1, 2, 3, 5, 8). Over 8 → split it.
- Linked to its epic; in the milestone and sprint.
- Test seams approved (the public methods the tests call).
- No open questions, or each one is answered or written down as an assumption.
- Needed content exists, or placeholder JSON is named.

## Definition of Done (every story, same checklist)
- Every acceptance criterion passes, checked on the **Android emulator** and the **iOS simulator**.
- Works **offline** (airplane mode).
- Khmer text shows correctly: no broken letters, nothing cut off (line height ≥ 1.5).
- Screens follow `docs/DESIGN.md` (colors, text styles, 48 × 48 touch targets, ✓/✗ icons not just color).
- `flutter analyze`: no issues. `dart format` applied.
- New logic has tests (normal, wrong input, edge case); `flutter test` passes.
- `qa-verifier`: PASS. `reviewer`: APPROVE (no blocking findings).
- The other team member has tested it.
- PR merged into `main` with `Closes #n`; issue closed.
- Docs updated if facts, architecture, or decisions changed.

## Definition of Done (release, "Ready to launch")
- Every P0 story is Done.
- Real Khmer content is in the app (no placeholder JSON).
- Khmer checked once on a real phone.
- A full demo run has no crash.
- Image and law sources are credited in the app.

## When to stop and ask the user
- A fact is missing or two sources conflict
- A change would alter `docs/` rules, add a dependency, or change architecture
- Anything destructive or irreversible (data, migrations, deploys, force-push)
- Scope grows beyond the task

## Task sizing
- A task should fit in one session and one reviewable diff.
- Bigger than that → split it in `state/tasks.md`.
