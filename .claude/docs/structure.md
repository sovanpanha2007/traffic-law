# Structure

> Where things go. If you're creating a file, check here first.
> If a new kind of file has no home, propose one and add it here.

## Repository layout
```
/
├── .claude/              # agent setup
├── lib/
│   ├── main.dart         # app entry (placeholder for now)
│   ├── model/            # immutable data classes
│   │   ├── learning/     # LearningTopic, LearningPoint, LearningProgress, lesson content
│   │   ├── quiz/         # Quiz, Question, QuizAttempt, UserAnswer
│   │   ├── achievement/  # UserBadge, Certificate
│   │   └── common/       # AppSettings
│   └── service/          # stateless rule classes (UserProgressService, UserAchievementService)
├── test/                 # mirrors lib/ by area
│   ├── support/fixtures.dart  # shared builders and fixed dates
│   ├── user_progress/    # quiz, progress, roadmap tests
│   ├── achievement/
│   └── model/
├── docs/                 # human-facing product docs (OVERVIEW_V2, ARCHITECTURE_V2, PLAN_V2, DESIGN)
├── android/ ios/         # platform folders
└── pubspec.yaml
```

## Placement rules
- New model → `lib/model/<area>/`. New rules → a method on a service in `lib/service/`.
- Screens: TODO: folder decided during `/plan`.
- Tests live in `test/`, grouped by area; reuse builders from `test/support/fixtures.dart`.
- No file over 300 lines — split it.

## Naming
| Thing | Convention | Example |
|---|---|---|
| Files | snake_case | `quiz_attempt.dart` |
| Classes | PascalCase | `QuizAttempt` |
| Functions / vars | camelCase | `startAttempt()` |
| Constants | lowerCamelCase (Dart style) | `passPercent` |
| Test files | `<name>_test.dart` | `quiz_test.dart` |
| Branches | `<type>/t<id>-<slug>` | `feat/t012-quiz-screen` |

## Do not touch
- `build/`, `.dart_tool/`, `coverage/` (generated)
- `pubspec.lock` by hand — change it only via `flutter pub`
