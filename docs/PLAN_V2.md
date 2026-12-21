# Traffic Law KH — Plan v2

Agreed on 2026-12-08. Planning only: no code for these features yet.

## 1. Decisions

| Topic | Decision |
|---|---|
| Languages | ~~English only for now~~ Superseded 2026-12-21: **Khmer only** (D-002 in `.claude/docs/decisions.md`) |
| Law | 2017 Law on Road Traffic only in the first version |
| Signs | Show only signs that have data. The team provides names and meanings as JSON |
| Badges | Each passed quiz gives its badge. All badges share one picture |
| Quiz time limit | 10 minutes |
| Final exam | 50 random questions from the learning points, 1 hour |
| Final exam lock | Open only when every quiz is passed |
| Certificate | Given for passing the final exam |

## 2. Assumptions (change if wrong)

- Pass mark is 80% (40 of 50 in the final exam).
- When time is up, the attempt is submitted and unanswered questions count as wrong.
- The final exam gives a certificate and no badge.
- The user types their name when claiming the certificate.
- The certificate says it is for practice in this app and is not a driving licence.

## 3. Sources

| Content | Source | Note |
|---|---|---|
| Law text and questions | [cambodia-law-dataset](https://github.com/rinn7e/cambodia-law-dataset), repo licence GPL-2.0 | Check against the Ministry of Justice original. English is AI-assisted |
| Sign images | Wikimedia Commons, "SVG road signs in Cambodia" | Public domain and CC BY-SA 4.0. Credit authors in the app |

TODO: ask the teacher what the GPL-2.0 licence means for this app.

## 4. Sign data format

```json
{
  "id": "W1-01",
  "category": "warning",
  "name": { "km": "TODO", "en": "TODO" },
  "meaning": { "km": "TODO", "en": "TODO" }
}
```

`id` is the code in the image file name. `category` is `warning`, `prohibitory`, `mandatory`, `priority` or `additional`.

## 5. Design

| Part | Plan |
|---|---|
| Text | Later: `LocalizedText` (`km`, `en`), falling back to the other language. Not built yet |
| Badges, certificate, EXP | `UserAchievementService`, see §8 |
| `UserProgressService.isExamUnlocked` | Every quiz point is completed; false if there are none |
| `UserProgressService.buildExam` | Takes questions from each learning point in turn, no repeats, new set on retry |
| Timer | Quiz has a time limit; the deadline is `startedAt` + limit |

Needed changes to current code:
- `submitQuiz` rejects unanswered questions, so it needs a time-up path.
- Question ids must be unique across the whole app.
- The final exam stores its question ids with the attempt, so a resumed exam keeps the same set.

## 6. Order of work

1. Move attempts out of `Quiz`.
2. Law and sign models, then their JSON.
3. Quiz questions.
4. Quiz time limit (check done).
5. Badges.
6. Final exam and certificate.
7. Saving on the phone, then screens.

## 7. Questions

Written in batches from the law (the drafts are already in Khmer and English) and reviewed by the team before use. Batch 1: [drafts/questions_batch1.json](drafts/questions_batch1.json) (10 questions, Articles 6 to 12).

The exam needs at least 50. With exactly 50, every exam has the same questions, so aim for 80 or more.

## 8. Achievements (`UserAchievementService`)

Agreed on 2026-12-11. Built: model changes, `UserAchievementService` (badges, certificate, EXP) and its tests. Not built: screens, saving on the phone.

### Pass check moves to the model

`Quiz.isPassedBy(attempt)` replaces `UserProgressService.isPassed`. Both services read it from the model, so neither service depends on the other.

### Model changes

| Model | Now | Change | Why |
|---|---|---|---|
| `AchievementBadge` | `id`, `title`, `imgPath` | Remove | One badge per quiz and one shared picture: the title comes from the quiz point, the picture is a constant |
| `UserBadge` | `id`, `badgeId`, `earnedAt` | `quizId`, `earnedAt` | One badge per quiz, so the quiz id is enough |
| `Certificate` | `id`, `holderName`, `title`, `description`, `appName` | `holderName`, `issuedAt` | The other text is the same on every certificate: static constants |

### Methods

| Method | Rule |
|---|---|
| `awardBadge(earned, quiz, attempt, earnedAt)` | After each topic quiz. Only if passed. Never twice for the same quiz |
| `hasBadge(quizId, earned)` | Is this badge earned? |
| `issueCertificate(exam, attempt, holderName, issuedAt)` | After the final exam. Only if passed. Name must not be empty |
| `attemptExp(quiz, attempt)` | EXP for one submitted attempt (below); 0 if failed or final exam |
| `totalExp(quizzes)` | Sum of each quiz's best attempt EXP. Worked out, not saved, so it can never disagree with the attempts |

### EXP

> Superseded 2026-12-21 by D-007 in `.claude/docs/decisions.md` (XP per correct answer, no farming). The code still uses the rule below until it is changed.


EXP comes from a **combo streak** of correct answers, checked in question order. Each correct answer adds 1 to the streak and gives EXP by its streak; a wrong answer gives 0 and resets the streak. EXP already earned is kept.

| Streak | 1 | 2 | 3 | 4 | 5 or more (cap) |
|---|---|---|---|---|---|
| EXP for that answer | 25 | 50 | 75 | 100 | 125 |

The table is the same for every quiz, so a longer quiz is worth more: full EXP = 25 + 50 + 75 + 100 + 125 × (questions − 4) for 5 or more questions (10 questions = 1,000; 20 questions = 2,250).

| Example (10 questions) | EXP |
|---|---|
| ✓✓✓✓✓✓✓✓✓✓ | 1,000 (full) |
| ✓✓✓✓✓✓✓✓✓✗ | 875 |
| ✓✓✓✓✗✓✓✓✓✓ | 625 |
| ✗✗✓✓✓✓✓✓✓✓ | 750 |
| ✓✓✗✓✓✓✗✓✓✓ | 375 |

- The quiz screen shows the combo ("🔥 3 in a row") and the EXP of each answer.
- If the learner changes an answer, only the last choice counts.
- An unanswered question (time up) counts as wrong.
- A failed attempt gives no EXP.
- Only the best attempt of each quiz counts, so retrying cannot farm EXP. A better retry raises the total.
- The final exam gives the certificate and no EXP.
- EXP is only a number on screen for now. No levels.
- No speed bonus.
