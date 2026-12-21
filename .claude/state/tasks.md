# Tasks

> The living plan. The main agent updates this as work moves.
> Tasks are GitHub issues (see `CLAUDE.local.md`). This file mirrors only the current goal.

## Current goal
Finish the pre-dev gate (issue #9, branch `9-pre-dev-gate`) so development can start on Sprint 1 (Tue 22 → Sun 27 Dec 2026; launch before 28 Dec).

## Sprint 1 — Tue 22 → Sun 27 Dec 2026 (board #3, Iteration "Sprint 1")
- **Goal:** A learner opens the app offline, sees the roadmap in Khmer with locked and open points, and reads a lesson point.
- **Capacity:** 2 people × 6 days × ~4 h = 48 h; 30% buffer → ~34 h. 1 pt ≈ 2 h (no velocity yet).
- **Scope (16 pts ≈ 32 h):** #18 1.1 roadmap offline (5, Sue) → #19 1.2 done/open/locked (5, Sue); #23 2.1 categories (3, Viseth), #24 2.2 lesson details (3, Viseth). #18 goes first (JSON loading).
- Stories stay Backlog until Viseth agrees the points, then → Ready.

## In progress
- [ ] **#9 Pre-dev gate** — Sprint 1 planned (all 8 answers "yes", 2026-12-21). Left: spikes, Flutter pin, README, PR template, final gate review.

## Next up (prioritized)
- [ ] Spikes (30–60 min each): Khmer text in Kantumruy Pro, load one JSON asset, save/restore progress.
- [ ] Pin the Flutter version; README (how to run); `.github/pull_request_template.md`.
- [ ] Final gate review, then PR `Closes #9` (on the user's yes).

## Blocked
- [ ] **#21** 1.4 Progress is kept after restart — Blocked by: user's yes to add `shared_preferences` 2.5.6 (pinned). User said "not yet"; decide when #21 is planned.

## Open questions
- Q-001: XP per correct answer, and does the combo stay? (D-007) — ask: Sue + Viseth
- Q-002: What does "weak" mean on the Dashboard topic bars? — ask: Sue
- Q-003: Where do traffic signs go? Assumed: categories with images inside lesson points (D-010) — ask: Sue
- Q-004: Final exam + certificate screens need a sketch before E4 (#16) stories — ask: Sue + Viseth
- Q-005: Story points for #18–#25 need Viseth's agreement (Definition of Ready) — ask: Viseth
- Q-006: Scope does not fit 6 days; a cut list is needed after Sprint 1 — ask: Sue

## Backlog / ideas
- Stories for E3 Quiz point (#11), E5 Badges (#15), E6 Dashboard (#14), E7 Khmer content (#17).

## Done
- [x] **#7** Add `.claude` workflow (PR #8 merged) — 2026-12-21
- [x] **#9** Definition of Ready and Done (`cb78a6b`) — 2026-12-21
- [x] **#9** Design flows, white-with-blue style, decisions D-002–D-009 (`7f24792`) — 2026-12-21
- [x] **#9** Epics realigned to the roadmap (lesson / quiz / final certificate points), #13 closed, D-010 (`d573e0e`) — 2026-12-21
- [x] **#9** Sprint 1 planned: Iteration field, 4 stories in Sprint 1, owners assigned — 2026-12-21
- [x] **#9** E1/E2 stories created: #18–#22 (epic #10), #23–#25 (epic #12) — 2026-12-21
- [x] **T-000** Set up `.claude` template — 2026-12-21
