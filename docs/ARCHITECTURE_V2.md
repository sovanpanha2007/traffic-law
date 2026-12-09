# Traffic Law KH — Architecture v2

The app teaches Cambodian traffic law. A learner follows a **roadmap** of lessons and quizzes, passes quizzes to unlock the next step, and earns rewards.

The code has three parts:

| Part | Folder | Job |
|---|---|---|
| Model | `lib/model/` | The things in the app (topic, quiz, attempt...) |
| Service | `lib/service/` | The rules: what the app can do with those things |
| Test | `test/` | Proof that the rules work |

```
Screens (not built yet)  ──►  Service (rules)  ──►  Model (data)
```

The older plan is in [ARCHITECTURE.md](ARCHITECTURE.md). Not built yet: screens, saving on the phone, loading content from JSON.

---

## 1. Model

### The story in one picture

```
LearningTopic          "Traffic signs"
 └─ LearningPoint      one step on the roadmap, two kinds:
     ├─ LessonPoint    a lesson to read
     │   └─ LessonContent ─ blocks: text and images
     └─ QuizPoint      a quiz to pass
         └─ Quiz ─ Questions ─ Answer options

The learner's side:
 QuizAttempt (one try) ─ UserAnswer (one answer per question)
 LearningProgress      (one record: "I finished this step")
```

### How they are related

| Relation | Meaning | Example |
|---|---|---|
| **Has many** (composition) | A part cannot live without its owner | a topic has points; a quiz has questions |
| **Is a** (inheritance) | Two kinds share a base class | `LessonPoint` and `QuizPoint` are `LearningPoint`s |
| **Points to by id** | Linked by an id, not stored inside | an attempt has a `quizId`; a progress record has a `pointId` |

### Content and user data

| Content (the same for everyone) | User data (different for each learner) |
|---|---|
| `LearningTopic`, `LearningPoint`, `LessonContent`, `Quiz`, `Question`, `AnswerOption` | `QuizAttempt`, `UserAnswer`, `LearningProgress` |

### Folders

```
lib/model/
├── common/    app_settings
├── learning/  learning_topic, learning_point, lesson_content, learning_progress
├── quiz/      quiz, question, quiz_attempt, user_answer
└── reward/    badge, user_badge, certificate
```

`AppSettings`, `Badge`, `UserBadge` and `Certificate` exist but no service uses them yet.

### Fixed rules stored in the model

- Pass mark: **80%** (`Quiz.passPercent`).
- Time limit: **10 minutes** for a topic quiz, **1 hour** for the final exam (`Quiz.timeLimit`).

### Decision: `UserAnswer.isCorrect` is kept

It is a **snapshot** of the result when the learner answered. The score can be counted without looking up the quiz. The service is the only code that sets it.

---

## 2. Service

Services keep no data. Each method takes objects in and gives a result back. A change returns a **new** object and leaves the old one alone.

### QuizService: taking a quiz

| Method | In simple words |
|---|---|
| `validateQuiz` | Is the quiz set up correctly? (it needs at least one question) |
| `startAttempt` | Begin a new try |
| `submitAnswer` | Save (or change) one answer |
| `isTimeUp` | Has the time run out? |
| `submitQuiz` | Finish the try (every question must be answered, unless time is up) |
| `calculateScore` | How many answers are correct? |
| `isPassed` | Did the learner reach 80%? |
| `getLatestAttempt` | Which finished try is the newest? |
| `getLatestReview` | What were the answers in that try? |
| `recordAttempt` | Add the try to the quiz history |

### ProgressService: what the learner finished

| Method | In simple words |
|---|---|
| `isPointCompleted` | Is this step done? |
| `completeLesson` | Mark a lesson as done |
| `recordQuizResult` | Mark a quiz as done, but only if passed |
| `completedPoints`, `totalPoints` | How many steps are done, and how many in total? |
| `roadmapPercent` | Overall progress in % |
| `isTopicCompleted` | Is the whole topic done? |

Progress is a list of `LearningProgress` records. `completeLesson` and `recordQuizResult` (passed only) take the old list and return a new one with one record added, never a duplicate.

### RoadmapService: what is unlocked

| Method | In simple words |
|---|---|
| `pointsOf` | List the steps of a topic |
| `isCompleted` | Is this step done? |
| `isAvailable` | Can the learner open this step? |
| `nextAvailablePoint` | What should the learner do next? |
| `completedCount` | How many steps of this topic are done? |

### Rules the services enforce

| Rule | Where |
|---|---|
| A step unlocks when the step before it is done | `isAvailable` |
| A finished step stays finished, even after a failed try later | `recordQuizResult` |
| An attempt only works with its own quiz | every `QuizService` method that takes both |
| Every question must be answered before submitting, unless time is up (then unanswered count as wrong) | `submitQuiz` |
| A submitted attempt cannot be changed | `submitAnswer`, `submitQuiz` |
| The same attempt cannot be saved twice | `recordAttempt` |
| A quiz needs questions, and question and option ids must be unique | `validateQuiz` |
| 100% only when everything is done (rounded down) | `roadmapPercent` |

### How they work together

```
RoadmapService.nextAvailablePoint        what is next?
  ├─ lesson → ProgressService.completeLesson
  └─ quiz   → QuizService: startAttempt → submitAnswer (each question) → submitQuiz
              → ProgressService.recordQuizResult (done only if passed)
```

---

## 3. Test

**68 tests, all pass.** Run them with `flutter test`.

### What we test

| File | Tests | Covers |
|---|---|---|
| `quiz_service_test.dart` | 43 | all of `QuizService` |
| `progress_service_test.dart` | 15 | `ProgressService` |
| `roadmap_service_test.dart` | 10 | `RoadmapService` |

Every method gets three kinds of test:

| Kind | Question it answers | Example |
|---|---|---|
| **Normal** | Does it work with good input? | a correct answer is marked correct |
| **Wrong input** | Does it refuse bad input? | an answer for another quiz throws an error |
| **Edge case** | Does it work at the limit? | exactly 80% passes; one second before the time limit is not time up |


## 4. Decisions and next steps

### Decided

| Topic | Decision | Why |
|---|---|---|
| Attempts | Stay inside `Quiz` | The review screen reads the latest attempt straight from the quiz |
| `UserAnswer.isCorrect` | Kept | A snapshot, so the score needs no quiz lookup |
| Time is up | The attempt is submitted as it is | Unanswered questions count as wrong, and it can still pass |
| Quiz with no questions | Rejected | A broken quiz is caught early |

### To do

| # | What | Why |
|---|---|---|
| 1 | Keep one of `isCompleted` and `isPointCompleted` | They do the same job |
| 2 | Rename `Badge` to `AchievementBadge` | It clashes with a Flutter widget. Do it before building screens |
| 3 | `getLatestAttempt`, `getLatestReview` to `latestAttempt`, `latestReview` | Dart style avoids `get` at the start of a name |
| 4 | Remove `pointsOf` and `calculateScore`, or use them | They only pass a value through |
| 5 | Reject `submittedAt` before `startedAt` | Today a try can finish before it started |
| 6 | Put the test helpers (`buildQuiz`, `lesson`) in one shared file | They are copied in two test files |
| 7 | Decide on `LearningProgress.topicId` | No service uses it yet. Keep it only if per-topic stats need it |
| 8 | Block `submitAnswer` after the time limit | Today an answer can still be added late. The screen must stop it until this is done |
