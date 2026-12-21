# Facts — Ground Truth

> Verified facts only. If something is a guess, it doesn't belong here — put it in
> `state/tasks.md` as an open question.
> Format: one fact per line. Add `(verified YYYY-MM-DD)` when it was checked.
> Mark anything uncertain as `UNVERIFIED` until confirmed.

## Product
- Name: Traffic Law KH (verified 2026-12-21)
- Purpose: help people in Cambodia learn the Law on Land Traffic (2017) in Khmer, to pass the license theory test.
- Users: Khmer-speaking learner drivers.
- Works offline, no account.
- Main flow: a roadmap — each topic is a list of points (lesson or quiz) that unlock one by one.
- Product rules and open questions: `docs/OVERVIEW_V2.md` (§6 lists the `TODO:` questions — ask, don't guess).
- Out of scope: TODO: confirm (see `docs/OVERVIEW_V2.md` §6).

## Tech stack
- Language: Dart, SDK `^3.13.7` (pubspec.yaml)
- Framework: Flutter, Material design
- Lint: `flutter_lints ^6.0.0`
- Database / storage: none yet (on-device saving not built)
- Hosting / infra: none — mobile app only, no server
- Package manager: `flutter pub`

## Current state (verified 2026-12-21)
- Built: models (`lib/model/`) and services (`UserProgressService`, `UserAchievementService`) with tests.
- Not built: screens, on-device saving, loading content from JSON. `lib/main.dart` is a placeholder.

## Fixed rules in the code
- Quiz pass mark: `Quiz.passPercent` = 80.
- Time limits: `Quiz.timeLimit` — 10 min per topic quiz, 1 h final exam.
- `UserAnswer.isCorrect` is a snapshot set only by the service, so scoring needs no quiz lookup.

## External services & APIs
- None.

## Constraints
- Class project (Year 3 CS). Launch date: TODO (first target Nov 30, 2026 passed).

## People
- Team: Viseth (team lead), Sue.
- Repo: https://github.com/sovanpanha2007/traffic-law

## Glossary
| Term | Meaning in this project |
|---|---|
| Topic | `LearningTopic` — a group of learning points |
| Point | `LearningPoint` — one step on the roadmap: `LessonPoint` or `QuizPoint` |
| Attempt | `QuizAttempt` — one try at a quiz, stored in `Quiz.attempts` |
| Progress | `LearningProgress` — one record per completed point, linked by `pointId` |
