# Traffic Law KH — Plan v2

Agreed on 2026-12-08. Planning only: no code for these features yet. The first plan is in [PLAN.md](PLAN.md).

## 1. Decisions

| Topic | Decision |
|---|---|
| Languages | Khmer and English, including quiz questions, answers and explanations |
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
| Text | `LocalizedText` (`km`, `en`). If one is missing, show the other |
| Settings | `AppLanguage.km` or `AppLanguage.en`. No service |
| Badges | `AchievementBadge` (`id`, `title`, `imagePath`, `quizId`), `UserBadge` (`badgeId`, `earnedAt`) |
| `BadgeService.awardBadge` | Adds the badge once when the attempt of that quiz is passed |
| `ExamService.isUnlocked` | Every quiz point is completed; false if there are none |
| `ExamService.buildExam` | Takes questions from each learning point in turn, no repeats, new set on retry |
| `CertificateService.issue` | Needs a passed `finalExam` attempt and a non-empty name |
| Timer | Quiz has a time limit; the deadline is `startedAt` + limit |

Needed changes to current code:
- `submitQuiz` rejects unanswered questions, so it needs a time-up path.
- Question ids must be unique across the whole app.
- The final exam stores its question ids with the attempt, so a resumed exam keeps the same set.

## 6. Order of work

1. Bilingual text and the language setting.
2. Move attempts out of `Quiz`.
3. Law and sign models, then their JSON.
4. Quiz questions.
5. Quiz time limit.
6. Badges.
7. Final exam and certificate.
8. Saving on the phone, then screens.

## 7. Questions

Written in batches from the law and reviewed by the team before use. Batch 1: [drafts/questions_batch1.json](drafts/questions_batch1.json) (10 questions, Articles 6 to 12).

The exam needs at least 50. With exactly 50, every exam has the same questions, so aim for 80 or more.
