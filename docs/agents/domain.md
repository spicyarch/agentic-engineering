# Domain Docs

How the engineering skills should consume this repo's domain documentation when exploring the codebase.

Two terms used throughout:

- **ADR** (architecture decision record): a dated, numbered document capturing one decision and its trade-offs.
- **Domain context**: a bounded area of the system with its own vocabulary.

## Before exploring, read these

- **`GLOSSARY.md`** at the repo root, or
- **`GLOSSARY-MAP.md`** at the repo root if it exists: it points at one `GLOSSARY.md` per context. Read each one relevant to the topic.
- **`docs/adr/`**: read ADRs that touch the area you're about to work in. In multi-context repos, also check `src/<context>/docs/adr/` for context-scoped decisions.

If any of these files don't exist, **proceed silently**. Don't flag their absence; don't suggest creating them upfront. The `/domain-modeling` skill (reached via `/grill-with-docs` and `/improve-codebase-architecture` — both part of the upstream skills package, not bundled in this repo) creates them lazily when terms or decisions actually get resolved.

## File structure

The trees below are an example layout for a project that uses this convention — not this repo's tree. This repo has neither `GLOSSARY.md` nor `docs/adr/` yet; until they exist, agents proceed silently (see above). For the interview flow that creates these files, see [docs/how-to/bootstrap-a-new-project.md](../how-to/bootstrap-a-new-project.md).

Single-context repo (most repos):

```
/
├── GLOSSARY.md
├── docs/adr/
│   ├── 0001-task-based-model-selection.md
│   └── 0002-rate-limit-fallback-chain.md
└── src/
```

### Optional: multi-context repositories

Presence of `GLOSSARY-MAP.md` at the root switches the layout:

```
/
├── GLOSSARY-MAP.md
├── docs/adr/                          ← system-wide decisions
└── src/
    ├── routing/
    │   ├── GLOSSARY.md
    │   └── docs/adr/                  ← context-specific decisions
    └── fallback/
        ├── GLOSSARY.md
        └── docs/adr/
```

## Use the glossary's vocabulary

When your output names a domain concept (in an issue title, a refactor proposal, a hypothesis, a test name), use the term as defined in `GLOSSARY.md`. Don't drift to synonyms the glossary explicitly avoids.

If the concept you need isn't in the glossary yet, that's a signal: either you're inventing language the project doesn't use (reconsider) or there's a real gap (note it for `/domain-modeling`).

## Flag ADR conflicts

If your output contradicts an existing ADR, surface it explicitly rather than silently overriding:

> _Contradicts ADR-0002 (the fallback chain stops instead of cycling), but worth reopening because…_
