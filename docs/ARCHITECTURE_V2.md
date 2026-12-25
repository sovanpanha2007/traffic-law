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
     │   └─ LessonCard ─ article, title, body, optional image
     └─ QuizPoint      a quiz to pass
         └─ Quiz ─ Questions ─ Answer options

The learner's side:
 QuizAttempt (one try) ─ UserAnswer (one answer per question)
 KnownCard (one lesson card the learner knows)
 LearningProgress      (one record: "I finished this step")
```

### How they are related

| Relation | Meaning | Example |
|---|---|---|
| **Has many** (composition) | A part cannot live without its owner | a topic has points; a quiz has questions |
| **Is a** (inheritance) | Two kinds share a base class | `LessonPoint` and `QuizPoint` are `LearningPoint`s |
| **Points to by id** | Linked by an id, not stored inside | a progress record has a `pointId`; an answer has a `questionId` |

### Content and user data

| Content (the same for everyone) | User data (different for each learner) |
|---|---|
| `LearningTopic`, `LearningPoint`, `LessonCard`, `Quiz`, `Question`, `AnswerOption` | `QuizAttempt`, `UserAnswer`, `KnownCard`, `LearningProgress` |

### Folders

```
lib/model/
├── common/    app_settings
├── learning/  learning_topic, learning_point, lesson_card, known_card, learning_progress
├── quiz/      quiz, question, quiz_attempt, user_answer
└── achievement/  user_badge, certificate
```

`AppSettings` exists but no service uses it yet. `UserBadge` and `Certificate` are used by `UserAchievementService`.

### Fixed rules stored in the model

- Pass mark: **80%** (`Quiz.passPercent`), checked by `Quiz.isPassedBy(attempt)`.
- Time limit: **10 minutes** for a topic quiz, **1 hour** for the final exam (`Quiz.timeLimit`).

### Decision: `UserAnswer.isCorrect` is kept

It is a **snapshot** of the result when the learner answered. The score can be counted without looking up the quiz. The service is the only code that sets it.

---

## 2. Service

Services keep no data. Each method takes objects in and gives a result back. A change returns a **new** object and leaves the old one alone.

One service per job. `UserProgressService` holds everything about where the learner is: quizzes, finished steps and the roadmap. Its methods are in three parts below. `UserAchievementService` holds what the learner earns: badges, certificate and EXP (last part of this section).

### Quiz part: taking a quiz

| Method | In simple words |
|---|---|
| `validateQuiz` | Is the quiz set up correctly? (it needs at least one question) |
| `startAttempt` | Begin a new try |
| `submitAnswer` | Save (or change) one answer, only before time is up |
| `isTimeUp` | Has the time run out? |
| `submitQuiz` | Finish the try (every question must be answered, unless time is up) |
| `latestAttempt` | Which finished try is the newest? |
| `latestReview` | What were the answers in that try? |
| `recordAttempt` | Add the try to the quiz history |

### Progress part: what the learner finished

| Method | In simple words |
|---|---|
| `isPointCompleted` | Is this step done? |
| `startLessonRound` | Cards still to learn, in law order |
| `swipeKnow`, `swipeDontKnow` | Card leaves the stack / goes to the back |
| `markCardKnown` | Record one card as known, never twice |
| `completeLesson` | Mark a lesson as done, only when every card is known, never twice |
| `recordQuizResult` | Mark a quiz as done, but only if passed |
| `completedPoints`, `totalPoints` | How many steps are done, and how many in total? |
| `roadmapPercent` | Overall progress in % |
| `isTopicCompleted` | Is the whole topic done? |

Progress is a list of `LearningProgress` records. `completeLesson` and `recordQuizResult` (passed only) take the old list and return a new one with one record added, never a duplicate.

### Roadmap part: what is unlocked

| Method | In simple words |
|---|---|
| `isAvailable` | Can the learner open this step? |
| `nextAvailablePoint` | What should the learner do next? |

### Achievement service: what the learner earns

`UserAchievementService` (`lib/service/user_achievement_service.dart`). It reads the pass check from `Quiz.isPassedBy`, so it does not use `UserProgressService`.

| Method | In simple words |
|---|---|
| `hasBadge` | Is the badge for this quiz earned? |
| `awardBadge` | Add the badge after a passed topic quiz; an existing badge is kept, never added twice. The badge stores the id of the attempt that earned it |
| `issueCertificate` | Make the certificate after a passed final exam; the name must not be empty |
| `attemptExp` | EXP of one try: combo streak in question order (25, 50, 75, 100, then 125 each); 0 if failed or final exam |
| `totalExp` | Sum of the best try of each quiz; worked out each time, not saved |

### Rules the services enforce

| Rule | Where |
|---|---|
| A step unlocks when the step before it is done | `isAvailable` |
| A finished step stays finished, even after a failed try later | `recordQuizResult` |
| Every question must be answered before submitting, unless time is up (then unanswered count as wrong) | `submitQuiz` |
| A submitted attempt cannot be changed | `submitAnswer`, `submitQuiz` |
| No answer after the time limit, and no time before the start | `submitAnswer`, `submitQuiz` |
| The same attempt cannot be saved twice | `recordAttempt` |
| A quiz needs questions, and question and option ids must be unique | `validateQuiz` |
| 100% only when everything is done (rounded down) | `roadmapPercent` |
| A badge needs a passed topic quiz, and one badge per quiz | `awardBadge` |
| The certificate needs a passed final exam and a name | `issueCertificate` |
| Only the best try of each quiz counts for EXP | `totalExp` |

### How they work together

```
UserProgressService
nextAvailablePoint                       what is next?
  ├─ lesson → completeLesson
  └─ quiz   → startAttempt → submitAnswer (each question) → submitQuiz
              → recordQuizResult (done only if passed)
```

---

## 3. Test

**64 tests, all pass.** Run them with `flutter test`.

### What we test

| File | Tests | Covers |
|---|---|---|
| `model/quiz_test.dart` | 4 | pass check (`Quiz.isPassedBy`) |
| `user_progress/quiz_test.dart` | 37 | quiz part |
| `user_progress/progress_test.dart` | 14 | progress part |
| `user_progress/roadmap_test.dart` | 9 | roadmap part |

Every method gets three kinds of test:

| Kind | Question it answers | Example |
|---|---|---|
| **Normal** | Does it work with good input? | a correct answer is marked correct |
| **Wrong input** | Does it refuse bad input? | an answer for a question not in the quiz throws an error |
| **Edge case** | Does it work at the limit? | exactly 80% passes; one second before the time limit is not time up |


## 4. Decisions and next steps

### Decided

| Topic | Decision | Why |
|---|---|---|
| Attempts | Stay inside `Quiz` | The review screen reads the latest attempt straight from the quiz |
| `UserAnswer.isCorrect` | Kept | A snapshot, so the score needs no quiz lookup |
| Time is up | The attempt is submitted as it is, and later answers are refused | Unanswered questions count as wrong, and it can still pass |
| "Is this step done?" | `isPointCompleted` is the only one. The roadmap part asks it | One place for the rule |
| Links between models | The parent holds its children; a child does not store its parent's id | Each link is saved once, so the two can never disagree |
| No `userId` | User data has no user id | The app is offline with no account: one phone is one learner |
| Services | One per job: `UserProgressService` and `UserAchievementService` | Services that depend on each other serve one job, so they are one service |
| Quiz with no questions | Rejected | A broken quiz is caught early |

### To do

| # | What | Why |
|---|---|---|
| 1 | Move the answer-time check to the screen too | The service refuses late answers, but the screen must show the timer and move on at time up |
