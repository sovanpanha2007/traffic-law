# Code Standards

> How code must be written. Reviewers check against this file.
> Rules marked **MUST** block a merge; **SHOULD** is strong advice.

## General
- **MUST** pass lint, format, type-check, and tests before a task is "done".
- **MUST** keep changes scoped to the task. No drive-by refactors — log them as tasks.
- **SHOULD** prefer clear over clever. Names explain intent.
- **SHOULD** keep functions small and single-purpose.
- **MUST NOT** leave commented-out code, debug logs, or TODOs without a task reference.

## Language / framework specifics
- **MUST** pass `flutter analyze` with no issues (`flutter_lints`) and be formatted with `dart format`.
- **MUST** keep models immutable: `final` fields, `const` constructors.
- **MUST** keep services stateless: take objects in, return a result; a change returns a **new** object and never mutates the input.
- **MUST** pass time into services (`DateTime now` parameter); never call `DateTime.now()` inside them.
- **SHOULD** put fixed rules as static constants on the model (e.g. `Quiz.passPercent`).

## Error handling
- **MUST** handle errors at boundaries (API routes, external calls, user input).
- **MUST NOT** swallow errors silently. Log with context or rethrow.
- Bad input → throw `ArgumentError`; an illegal action (already submitted, time up) → throw `StateError`.

## Testing
- **MUST** add or update tests for every behavior change.
- **SHOULD** test behavior, not implementation details.
- Each service method gets a normal case, a wrong-input case, and an edge case (e.g. exactly 80% passes; one second before the limit is not time up).
- Use fixed `DateTime`s from `test/support/fixtures.dart`, never `DateTime.now()`. Reuse its builders (`buildQuiz`) instead of building models inline.
- Coverage target: TODO: team to decide.
- Test types: unit tests (`flutter test`) for models/services; widget tests once screens exist.

## Security
- **MUST NOT** commit secrets, tokens, or `.env` files.
- **MUST** validate and sanitize all external input.

## Dependencies
- **MUST** get approval (log in `decisions.md`) before adding a new dependency.
- **SHOULD** prefer the standard library or existing deps.

## Git
- Commits: short action + task ID, e.g. `Add quiz screen T-012`
- Branches: `<type>/t<id>-<slug>` from up-to-date `main` (e.g. `feat/t012-quiz-screen`).
- One logical change per commit; mention the task ID.
- Agents commit but never push; push/PR only on the user's yes. Never force-push.
- PR description: what, why, how tested, screenshots for UI.

## Comments & docs
- Comment the **why**, not the what.
- Public functions/modules get a short doc comment.
