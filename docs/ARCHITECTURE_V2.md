# Traffic Law KH — Architecture v2

Describes the code in `lib/model/` and `lib/service/` as it is now. The older plan is still in [ARCHITECTURE.md](ARCHITECTURE.md).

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

```
lib/model/
├── common/   app_settings
├── learning/ learning_topic, learning_point, lesson_content, learning_progress
├── quiz/     quiz, question, quiz_attempt, user_answer
└── reward/   badge, user_badge, certificate
```

### Learning content

All text is English `String` for now. Khmer is planned for later (see [PLAN_V2.md](PLAN_V2.md)).

```
LearningTopic (id, title, iconPath?)
└── points: List<LearningPoint>      (id, topicId, title)   order = unlock order
    ├── LessonPoint
    │   └── LessonContent
    │       └── blocks: List<ContentBlock>
    │           ├── TextBlock  (text)
    │           └── ImageBlock (imagePath, caption?)
    └── QuizPoint
        └── Quiz (id, learningPointId?, type)
            ├── questions: List<Question>  (id, text, imagePath?, correctOptionId,
            │   └── options: List<AnswerOption>          explanation, lessonPointId?)
            └── attempts: List<QuizAttempt>
```

`QuizType` is `topic` or `finalExam`. `Quiz.passPercent` (80) is a `static const`. `timeLimit` comes from the type: 10 minutes for a topic quiz, 1 hour for the final exam.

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
| `validateQuiz` | checks unique question and option ids, options exist, correct option exists | `ArgumentError` |
| `startAttempt` | validates the quiz, returns an empty attempt | `ArgumentError` |
| `submitAnswer` | adds or replaces one answer | `StateError` if submitted, `ArgumentError` for an unknown question or option |
| `isTimeUp` | `now - startedAt >= quiz.timeLimit` | `ArgumentError` for another quiz |
| `submitQuiz` | sets `submittedAt` | `StateError` if submitted or a question is unanswered |
| `calculateScore` | number of correct answers | – |
| `isPassed` | submitted and `correct × 100 >= Quiz.passPercent × total` | – |
| `getLatestAttempt` | last **submitted** attempt in list order, or `null` | – |
| `getLatestReview` | its answers, in question order | – |
| `recordAttempt` | new `Quiz` with the attempt added | `ArgumentError` for a repeated attempt id |

`submitAnswer`, `submitQuiz`, `isPassed` and `recordAttempt` also throw `ArgumentError` for an attempt of another quiz. Answer lists returned by the service cannot be edited.

### ProgressService (needs `QuizService`)

| Method | Does |
|---|---|
| `isPointCompleted` | is the point id in the progress list |
| `completeLesson` | adds a lesson once |
| `recordQuizResult` | adds a quiz point once, only if passed; `ArgumentError` if the quiz is linked to another point |
| `completedPoints`, `totalPoints`, `roadmapPercent` | totals over all topics (percent is rounded down) |
| `isTopicCompleted` | every point done; an empty topic is not done |

### RoadmapService

| Method | Does |
|---|---|
| `pointsOf` | returns `topic.points` |
| `isCompleted` | same check as `isPointCompleted` |
| `isAvailable` | first point, a done point, or the previous point is done; `ArgumentError` if the point is not in the topic |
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

What a senior developer would change. The bugs are fixed; 5.2 to 5.4 are still open.

### 5.1 Bugs (fixed, each has a test)

1. An attempt of another quiz was accepted.
2. `submitQuiz` only compared the number of answers.
3. Duplicate option ids were allowed.
4. The same attempt could be recorded twice.
5. A submitted attempt's answers could be edited.
6. `roadmapPercent` showed 100 with one point left.
7. A completed point could show as locked.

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
| A topic is weak under 70% ([OVERVIEW.md](OVERVIEW.md) §7) | Only a pass mark, always 80 |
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

On this code: 60 tests, all pass.

## 8. Suggested order of work

1. Move `attempts` out of `Quiz`.
2. Clean up naming and unused code.
3. Add JSON loading and storage, then screens.
