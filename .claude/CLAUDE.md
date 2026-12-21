# CLAUDE.md — Agent Entry Point

> This is the ONLY file loaded automatically every session. Keep it short.
> Everything else is read on demand, following the read order below.

## 1. Project in one line
Traffic Law KH — a Flutter app (Android/iOS) that teaches Cambodian traffic law in Khmer, offline, no account. Class project, team of two.

## 2. Read order (every session)
1. `state/handoff.md` — where the last session stopped. **Always read first.**
2. `state/tasks.md` — what's in progress and what's next.
3. `docs/facts.md` — ground truth about the project. Read before making assumptions.
4. Read other docs only when the task touches them (see map below).

## 3. Map — where truth lives (one fact, one place)
| Question | File |
|---|---|
| What is true about this project? (stack, users, constraints, env, URLs) | `docs/facts.md` |
| Why did we choose X? | `docs/decisions.md` |
| How is the system built? (components, data flow) | `docs/architecture.md` |
| Where does code go? (folders, naming) | `docs/structure.md` |
| How must code be written? | `docs/code-standards.md` |
| How should the UI look and behave? | `docs/design.md` |
| How do we work? (plan → build → review → handoff) | `docs/workflow.md` |
| What are we doing now / next? | `state/tasks.md` |
| Where did the last session stop? | `state/handoff.md` |
| Who does what? | `agents/*.md` |
| How to do it well? (design interview, test-first, retros, writing agent docs) | `skills/*/SKILL.md` |

## 4. Source-of-truth order (when things conflict)
1. The user's explicit instruction in this session
2. `docs/facts.md`
3. `docs/decisions.md` (newest entry wins)
4. `docs/code-standards.md`, `docs/structure.md`, `docs/architecture.md`, `docs/design.md`
5. The existing code
6. Your own assumptions — **last, and always stated out loud**

If two sources conflict, **stop and flag it** to the user. Do not silently pick one. Fix the losing file once resolved.

## 5. Hard rules
- Never invent facts. If it isn't in `docs/facts.md` or the code, ask or mark it `UNVERIFIED`.
- Never duplicate a fact across files — link to its home instead.
- Every non-trivial decision gets an entry in `docs/decisions.md`.
- Update `state/tasks.md` as work moves; update `state/handoff.md` before ending a session (`/handoff`).
- Don't change `docs/` rules files without the user's approval. `state/` files you update freely.
- Small, reviewable changes. Run tests/lint before calling anything done.
- Never push, open a PR, or merge without the user's explicit yes.
- Refer to doc sections by **file + heading name** (e.g. `code-standards.md → Testing`), never by number.
- If the repo also has an `AGENTS.md` (used by other AI tools), it holds commands and conventions:
  read it too, and keep one copy of each fact — link instead of duplicating.

## 6. Commands
- `/start` — load context, reconcile with git, report status
- `/status` — short summary: in flight, waiting on me, blocked, next
- `/plan <goal>` — break a goal into tasks in `state/tasks.md`
- `/run <task>` — one task end to end: build → QA → review → fix loop → PR (on my yes)
- `/review` — run the reviewer agent on current changes
- `/handoff` — write the session handoff
- `/grilling` — stress-test an idea any time (also runs inside `/plan`)
- `/retro` — review a session and propose improvements to this setup

## 7. Quick reference (fill per project)
- Install: `flutter pub get`
- Run dev: `flutter run`
- Test: `flutter test` (one file: `flutter test test/user_progress/quiz_test.dart`; one test: `flutter test --plain-name "<name>"`)
- Lint/format: `flutter analyze` · `dart format lib test`
- Type-check: covered by `flutter analyze`
- Build: `flutter build apk` / `flutter build ios`
