# Traffic Law KH — Overview v2

> Flutter class project, Year 3 CS · Team: Viseth (team lead) and Sue
> Repo: https://github.com/sovanpanha2007/traffic-law

This version matches the current code. The first plan is in [OVERVIEW.md](OVERVIEW.md), and the code is described in [ARCHITECTURE_V2.md](ARCHITECTURE_V2.md).

## 1. Problem

In Cambodia, you must pass a theory test and a practical test to get a driving license. The official Law on Land Traffic (2017) is long, uses legal language, and is hard to read on a phone. Details are in [OVERVIEW.md](OVERVIEW.md) §1.

## 2. Solution

**Traffic Law KH** is a mobile app (Android and iOS) that helps people learn traffic law **in Khmer**. The goal is to work offline with no account.

## 3. Main user flow

Learning is a **roadmap**: each topic is a list of points that unlock one by one.

```
Pick a topic → read a lesson → take its quiz → pass → next point unlocks
                                         └─ fail → try again
```

## 4. Rules in the code

- A point unlocks when the point before it is completed. The first one is always open.
- A lesson is completed when every card is known (the last card is swiped left). It is recorded once.
- A quiz point is completed when the attempt is passed. The pass mark is always **80%**.
- Every question must be answered before submitting, unless time is up. Then the quiz is submitted as it is and unanswered questions count as wrong.
- A quiz needs at least one question.
- A completed point stays completed after a later failed attempt.
- A topic is completed when all its points are done. An empty topic is not completed.

## 5. Status

| Part | State |
|---|---|
| Data classes (models) | Done |
| Quiz, progress and roadmap rules (services) | Done |
| Tests | 71 tests, all pass |
| Screens | Not started |
| Saving progress on the phone | Not started |
| Lesson and question content | Not started |

## 6. Open decisions

- TODO: new launch date (the first target, Nov 30, 2026, has passed).
- TODO: are the law PDF reader and road signs still in scope? The code has no classes for chapters or sign categories.
- TODO: are the mistakes list and "Practice my mistakes" still in scope? No service does this.
- TODO: pass mark 80% (code) and "weak under 70%" (first plan): which rules apply?
- TODO: are badges, certificate and final exam in scope? The classes exist but no service uses them.
