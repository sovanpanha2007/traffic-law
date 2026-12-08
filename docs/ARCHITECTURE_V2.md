# Traffic Law KH — Architecture v2

Describes the code in `lib/model/` and `lib/service/` as it is now (branch `model-step1-content`, including uncommitted work). The older plan is still in [ARCHITECTURE.md](ARCHITECTURE.md).

## 1. What exists today

| Layer | Folder | State |
|---|---|---|
| Model (the data classes) | `lib/model/` | Written |
| Service (the business rules) | `lib/service/` | 3 services |
| Tests | `test/` | Written |
| Screens | `lib/main.dart` | Only "Hello World" |
| Storage, JSON loading | – | Not written |

The model and service files import no Flutter code, so they can be tested without a screen.

```
screens (not built) ──► services ──► models
                           │
        ProgressService ───┘──► QuizService
```

Services keep no state. Each method takes data and returns a result. A change returns a **new** object or list.

## 2. Models

### Learning content

```
LearningTopic (id, title, iconPath?)
└── points: List<LearningPoint>      (id, topicId, title)   order = unlock order
    ├── LessonPoint
    │   └── LessonContent
    │       └── blocks: List<ContentBlock>
    │           ├── TextBlock  (text)
    │           └── ImageBlock (imagePath, caption?)
    └── QuizPoint
        └── Quiz (id, learningPointId?, type, passPercent = 80)
            ├── questions: List<Question>  (id, text, imagePath?, correctOptionId,
            │   └── options: List<AnswerOption>          explanation, lessonPointId?)
            └── attempts: List<QuizAttempt>
```

`QuizType` is `topic` or `finalExam`. No service treats `finalExam` differently yet.

### User data

| Model | Fields | Used by a service? |
|---|---|---|
| `QuizAttempt` | `id`, `quizId`, `startedAt`, `submittedAt?`, `answers` | Yes |
| `UserAnswer` | `questionId`, `selectedOptionId`, `isCorrect` | Yes |
| `LearningProgress` | `pointId`, `topicId`, `completedAt` | Yes |
| `Badge`, `UserBadge` | badge and the date it was earned | No |
| `Certificate` | `holderName`, `title`, `description`, `appName` | No |
| `AppSettings` | `language` | No |

`QuizAttempt` has three getters: `isSubmitted`, `correctCount`, `wrongCount`.

## 3. Services

### QuizService

| Method | Does | Throws |
|---|---|---|
| `validateQuiz` | checks pass mark 0–100, unique question ids, options exist, correct option exists | `ArgumentError` |
| `startAttempt` | validates the quiz, returns an empty attempt | `ArgumentError` |
| `submitAnswer` | adds or replaces one answer | `StateError` if submitted, `ArgumentError` for an unknown question or option |
| `submitQuiz` | sets `submittedAt` | `StateError` if submitted or the answer count differs |
| `calculateScore` | number of correct answers | – |
| `isPassed` | submitted and `correct × 100 >= passPercent × total` | – |
| `getLatestAttempt` | last **submitted** attempt in list order, or `null` | – |
| `getLatestReview` | its answers, in question order | – |
| `recordAttempt` | new `Quiz` with the attempt added | – |

### ProgressService (needs `QuizService`)

| Method | Does |
|---|---|
| `isPointCompleted` | is the point id in the progress list |
| `completeLesson` | adds a lesson once |
| `recordQuizResult` | adds a quiz point once, only if passed; `ArgumentError` if the quiz is linked to another point |
| `completedPoints`, `totalPoints`, `roadmapPercent` | totals over all topics (percent is rounded) |
| `isTopicCompleted` | every point done; an empty topic is not done |

### RoadmapService

| Method | Does |
|---|---|
| `pointsOf` | returns `topic.points` |
| `isCompleted` | same check as `isPointCompleted` |
| `isAvailable` | first point, or the previous point is done; `ArgumentError` if the point is not in the topic |
| `nextAvailablePoint` | first unlocked point that is not done, or `null` |
| `completedCount` | done points in one topic |

## 4. Main flow

```
RoadmapService.nextAvailablePoint(topic, progress)
 ├─ LessonPoint ─► ProgressService.completeLesson
 └─ QuizPoint   ─► QuizService.startAttempt
                   ─► submitAnswer (each question)
                   ─► submitQuiz
                   ─► recordAttempt            (keeps history)
                   ─► ProgressService.recordQuizResult   (unlocks next if passed)
```

The caller must call both `recordAttempt` and `recordQuizResult`. Nothing does it in one step.

## 5. Code review

What a senior developer would change. Nothing in `lib/` has been changed yet.

### 5.1 Bugs (not covered by the tests in the repo)

| # | Problem | Effect | Fix |
|---|---|---|---|
| 1 | `attempt.quizId` is never checked (`submitAnswer`, `submitQuiz`, `isPassed`, `recordAttempt`, `recordQuizResult`) | A passed attempt from **another quiz** completes this point | One private `_requireSameQuiz(quiz, attempt)` helper |
| 2 | `submitQuiz` compares only the **number** of answers | Answers for unknown questions can be submitted | Compare the set of question ids |
| 3 | `validateQuiz` allows duplicate option ids | Two options are both "correct" | Check ids with a `Set`, as for questions |
| 4 | `recordAttempt` accepts the same attempt twice | History has duplicates | Reject a repeated id |
| 5 | Lists inside a submitted attempt can still be edited | A final result can change | `List.unmodifiable` |
| 6 | `roadmapPercent` rounds 199/200 up to 100 | Shows finished while one point is left | Use `~/` (round down) |
| 7 | `isAvailable` locks a **completed** point if the one before it is not done | After a content update, finished lessons look locked | Return `true` first if the point is completed |

### 5.2 Consistency

| Finding | Suggestion |
|---|---|
| Ids are `String` in most models, `int` in `Badge`, `UserBadge`, `Certificate` | Use `String` everywhere |
| `imgPath`, `imagePath`, `iconPath` | `imagePath` (and `iconPath` only for icons) |
| `Badge` has the same name as a Flutter material widget | Rename to `AchievementBadge` before building screens |
| "Is it completed?" is written in both `ProgressService` and `RoadmapService` | Keep one |
| `getLatestAttempt`, `getLatestReview` start with `get` (Effective Dart advises against it) | `latestAttempt`, `latestReview` |
| `ProgressService` has a `const` constructor, the other two do not | Give all three `const` |
| `LearningPoint` and `ContentBlock` are `abstract` | Make them `sealed`, so a `switch` must handle every type |
| `lib/model/`, `lib/service/` differ from `models/`, `data/` in ARCHITECTURE.md | Keep the current names and treat v2 as correct |

### 5.3 Complexity

The code is small and easy to read. The data is tiny, so speed is not a problem. These are about having less code.

| Finding | Simpler form |
|---|---|
| `completeLesson` and `recordQuizResult` build the same entry | One private `_complete(progress, point, at)` |
| `nextAvailablePoint` checks "not done" and "available" | The first point that is not done is always available |
| `getLatestReview` has a nested loop | Build a map from question id to answer |
| `_copy` and `recordAttempt` list every field by hand | `copyWith` on `QuizAttempt` and `Quiz` |
| `pointsOf` and `calculateScore` only forward a value | Remove, unless screens need them |
| `AppSettings`, `Badge`, `UserBadge`, `Certificate` are unused | Remove until a feature needs them |

### 5.4 Design (decide before storage and JSON work)

1. **`Quiz` holds `attempts`.** Content never changes, user history does. Store attempts outside `Quiz`, like `LearningProgress`. Do this first: it removes `recordAttempt` and the two-step flow.
2. **The same link is stored twice.** `QuizPoint.quiz` and `Quiz.learningPointId` can disagree, and so can `LearningPoint.topicId` and the topic that holds it.
3. **Time order is not checked.** `submittedAt` may be before `startedAt`.
4. **A quiz with no questions** can be started and submitted, but never passed. Should `validateQuiz` reject it?

## 6. Differences from the product docs

The team should decide which side is right.

| Product docs say | Code does |
|---|---|
| A topic is weak under 70% ([OVERVIEW.md](OVERVIEW.md) §7) | Only a pass mark, default 80 |
| Mistakes list, "Practice my mistakes" | No service for it |
| Law PDF chapters, road signs | No models for chapters or sign categories |
| All topics open | Points unlock one by one |
| Content from JSON, progress saved on the phone | No `fromJson`, no storage |
| No badges or certificate listed | Models exist |

`docs/mileStone2.md` describes the old classes (`SignTopic`, `gradeQuiz`, `QuizResult`) and is out of date.

## 7. Tests

```
flutter test
```

On this code: 46 tests, all pass. They do not cover the bugs in section 5.1, so add a test with each fix.

## 8. Suggested order of work

1. Fix bugs 1–7.
2. Move `attempts` out of `Quiz`.
3. Clean up naming and unused code.
4. Add JSON loading and storage, then screens.
