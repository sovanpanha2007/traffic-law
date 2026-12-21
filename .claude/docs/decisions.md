# Decisions Log

> Append-only. Never edit an old decision — supersede it with a new one.
> Newest at the top. This answers "why is it like this?"

## Template
```
### D-000 — {{Short title}}
- Date: YYYY-MM-DD
- Status: Accepted | Superseded by D-xxx
- Context: what problem forced a choice
- Decision: what we chose
- Alternatives: what we rejected and why
- Consequences: what this makes easier / harder
```

---

### D-011 — Visual style: white + one blue, solid status colors
- Date: 2026-12-21
- Status: Accepted
- Context: The user wants an official, formal, premium look with minimal text, based on a reference screen with rounded cards and one accent.
- Decision: White screen, light-gray `#F2F4F7` cards, one accent blue `#1F5EFF`, solid fills with white text for correct / wrong / weak, Kantumruy Pro. Details in `docs/DESIGN.md` → Colors, Look and feel.
- Alternatives: Dark blue + white with pale tints (too plain, user rejected the tints); dark background with lime or blue (felt like a game).
- Consequences: Replaces the old dark-blue palette; every text pair is measured for WCAG AA.

### D-010 — Roadmap points: lesson, quiz, final certificate
- Date: 2026-12-21
- Status: Accepted (refines D-004)
- Context: The roadmap sketch has only lesson and quiz points, ending with a final certificate point. The epics still had separate law reader and road sign parts.
- Decision: A roadmap point is a lesson point (categories → lesson details) or a quiz point. The last point is the final certificate point (final exam → certificate). No separate sign point: signs are content inside lesson points.
- Alternatives: A separate sign step with a sign grid — dropped, the sketch doesn't have it.
- Consequences: Epics renamed to match (E1 Roadmap … E6 Dashboard); the road signs epic is closed.

### D-009 — Quiz flow: time up, quit, retake
- Date: 2026-12-21
- Status: Accepted
- Context: The quiz screens needed rules for time up, leaving early and retaking.
- Decision: Time up submits the quiz automatically (Pass/Fail screen). Back asks "Quit quiz?"; quitting is not an attempt. A passed quiz can be retaken; the Dashboard retake opens the tapped topic's quiz.
- Alternatives: Count a quit as a failed attempt — rejected, it punishes leaving by mistake.
- Consequences: The screen must not record an attempt on quit.

### D-008 — Reviewed state for wrong answers
- Date: 2026-12-21
- Status: Accepted
- Context: The quiz dashboard lists wrong answers with "review ›" to the lesson content.
- Decision: Opening "review ›" marks that wrong answer as reviewed. Kept in the MVP as new saved state.
- Alternatives: Drop the reviewed mark — rejected by the team.
- Consequences: New saved data: reviewed question ids per quiz.

### D-007 — XP only from quizzes, no farming
- Date: 2026-12-21
- Status: Accepted
- Context: XP needed a clear rule for retakes and for content viewing.
- Decision: XP comes only from quizzes, per correct answer. On a retake, XP only for questions not answered correctly before; at 100% a retake gives nothing. Viewing content gives no XP. Supersedes the combo-streak EXP in `docs/PLAN_V2.md` → Achievements. TODO: XP amount per correct answer; does the combo stay?
- Alternatives: Best-attempt combo EXP (PLAN_V2) — replaced; XP for viewing content — rejected.
- Consequences: `attemptExp` / `totalExp` must change, with tests.

### D-006 — Lesson done = every content page viewed
- Date: 2026-12-21
- Status: Accepted
- Context: The topic screen shows ✓ per viewed page and a progress ring.
- Decision: A lesson step is done when all its content pages are viewed. No "Done" button.
- Alternatives: A "Done" button — rejected, the sketch uses viewed pages.
- Consequences: Content pages need ids; new saved field: viewed content ids per point.

### D-005 — Unlock rule: first point or previous quiz passed
- Date: 2026-12-21
- Status: Accepted
- Context: The roadmap sketch unlocks by quiz, not by every step.
- Decision: A point is open if it is the first point, or the quiz before it is passed.
- Alternatives: Open when the step before is done (current `isAvailable`) — replaced.
- Consequences: `isAvailable` and its tests must change.

### D-004 — 3-tab app; law and signs only as roadmap steps
- Date: 2026-12-21
- Status: Accepted
- Context: The user's sketch of the main screens.
- Decision: Bottom nav: Home (the roadmap), Badges, Dashboard. Law text and signs appear only as roadmap steps (lesson step, sign step). No separate Law, Signs or Library screen. Final exam / certificate screens and streaks skipped for now.
- Alternatives: A Home with 4 cards and separate Law and Signs sections — rejected.
- Consequences: Epics E3 Law reader and E4 Road signs on GitHub no longer match (to be decided).

### D-003 — Content: one JSON file per topic
- Date: 2026-12-21
- Status: Accepted
- Context: Two people write content at the same time.
- Decision: `assets/content/topics/<id>.json` per topic, plus `topics.json` listing topics in order.
- Alternatives: One big file, split by type, spreadsheet → JSON, SQLite file — rejected.
- Consequences: Fewer merge conflicts; a loader reads the index, then each topic.

### D-002 — App is Khmer only
- Date: 2026-12-21
- Status: Accepted
- Context: Language at launch.
- Decision: Khmer only, for UI and content. Supersedes the 2026-12-09 "English only in the models for now" in `docs/PLAN_V2.md` → Decisions.
- Alternatives: English first, Khmer later — rejected.
- Consequences: All content must be written in Khmer before launch.

### D-001 — Use this .claude template as the agent workflow
- Date: 2026-12-21
- Status: Accepted
- Context: Need a consistent, reusable agent setup across projects.
- Decision: Adopt the `.claude/` template (docs = rules, state = progress, agents = roles).
- Alternatives: Ad-hoc prompts per project — rejected, inconsistent and loses context between sessions.
- Consequences: Must keep `state/` updated each session.
