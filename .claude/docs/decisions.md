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

### D-001 — Use this .claude template as the agent workflow
- Date: 2026-12-21
- Status: Accepted
- Context: Need a consistent, reusable agent setup across projects.
- Decision: Adopt the `.claude/` template (docs = rules, state = progress, agents = roles).
- Alternatives: Ad-hoc prompts per project — rejected, inconsistent and loses context between sessions.
- Consequences: Must keep `state/` updated each session.
