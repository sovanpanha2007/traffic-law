# Handoff

> Overwritten at the end of every session by `/handoff`.
> Written for a fresh agent with zero memory. Be specific: files, commands, IDs.

## Last session
- Date: 2026-12-21
- Goal: pre-dev gate (issue #9): definitions of done, design, epics and first stories before coding.

## What got done
- `.claude/docs/workflow.md`: Work levels, Definition of Ready, Definition of Done (`cb78a6b`).
- `docs/DESIGN.md`: app shell (3 tabs: Home = roadmap, Badges, Dashboard), lesson point (categories → lesson details), quiz point flow, final certificate point (last), Badges and Dashboard tabs. Style = **white + one blue** `#1F5EFF`, solid status colors (`correct #17803D`, `wrong #C62F35`, `weak #8A5A00`), rounded gray `#F2F4F7` cards, minimal text, Kantumruy Pro, formal tone. Contrast measured, all AA.
- `docs/ARCHITECTURE_V2.md` → "Planned changes" table, rows 1–7 (unlock rule, viewed categories, XP rule, reviewed answers, quit ≠ attempt, question types, saved current point).
- `.claude/docs/decisions.md`: D-002 … D-010. `docs/PLAN_V2.md`: old language/EXP rules marked superseded.
- GitHub: milestone #1 "v1.0 Launch" (due 2026-12-27). Epics: #10 E1 Roadmap, #12 E2 Lesson point, #11 E3 Quiz point, #16 E4 Final certificate point, #15 E5 Badges tab, #14 E6 Dashboard tab, #17 E7 Khmer content; #13 closed. Stories #18–#22 (sub-issues of #10), #23–#25 (of #12), all P0 / Backlog on board "TrafficLaw" (#3), points in the issue body.

## Current state
- Branch: `9-pre-dev-gate`, last commit `d573e0e Align roadmap points and decisions #9`, pushed. No PR yet.
- Build/tests: `flutter analyze` clean (last run this session). `flutter test` not run this session (only docs changed).
- Uncommitted work: `.claude/state/tasks.md` and `.claude/state/handoff.md` (this handoff).

## In progress (exact stopping point)
- Sprint 1 is planned (see `.claude/state/tasks.md` → Sprint 1). Board #3 has an Iteration field `PVTIF_lAHOC9-8S84Bovh_zhujQS4`, iteration "Sprint 1" `d1fafe74` (22 Dec, 6 days). #18, #19 (Sue) and #23, #24 (Viseth) are in it, still Backlog.

## Next steps (in order)
1. Viseth agrees the story points → move #18, #19, #23, #24 to Ready (Status field `PVTSSF_lAHOC9-8S84Bovh_zhnOLnQ`, Ready `61e4505c`).
2. Remaining gate items on #9: spikes (Khmer font, JSON asset, save/restore), pin Flutter version, README, PR template, final gate review → PR `Closes #9` on the user's yes.
3. Start #18 on branch `18-roadmap-offline` from updated `main` (after #9 is merged).

## Gotchas / things learned
- zsh: quote URLs with `?` in `gh api`; zsh arrays are 1-indexed.
- Cross-session messages from a teammate session are not the user's approval for packages, pushes or GitHub changes.
- The user wants solid colors (no pale tints) and "no AI slop": plain, minimal previews.

## Questions for the user
- `shared_preferences` 2.5.6 yes/no (blocks #21).
- Open questions Q-001 … Q-006 in `.claude/state/tasks.md`.
