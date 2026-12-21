# Architecture

> For now the architecture lives in [`docs/ARCHITECTURE_V2.md`](../../docs/ARCHITECTURE_V2.md) (matches the current code).
> When `/plan` re-architects the app, move it here and delete the V2 file — one fact, one place.

## Overview (short)
```
Screens (not built)  ──►  Service (rules)  ──►  Model (data)
```
- **Model** (`lib/model/`): plain immutable classes with `const` constructors.
- **Service** (`lib/service/`): stateless. Every method takes objects in and returns a result; a change returns a **new** object and never mutates the input. Full rule table: `docs/ARCHITECTURE_V2.md` §2.
- Not built yet: screens, saving on the phone, loading content from JSON (`lib/main.dart` is a placeholder).
