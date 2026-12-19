# Bootstrap a new project

Start a new repo with an interview instead of a blank slate: the `grill-with-docs` skill questions your plan, writes `GLOSSARY.md` and `docs/adr/` as you answer, and ends with a `SPEC.md` you hand to a multi-agent team. Interview time: about 20–40 minutes for a small project; 60–90 minutes for a real one with many open decisions.

## Prerequisites

- The [global OpenCode setup](set-up-opencode-globally.md)
- The `grilling`, `domain-modeling`, and `grill-with-docs` skills from [github.com/mattpocock/skills](https://github.com/mattpocock/skills)
- The `squad` CLI: `npm install -g @bradygaster/squad-cli`
- `jq`

## 1. Start the project

Create the repo, then scaffold `.squad/` for Squad from inside it:

```bash
cd ~/code/my-new-project
~/code/spicyarch/agentic-engineering/scripts/new-squad-project.sh .
```

The script runs `squad init --client opencode`, merges [`examples/squad-config.json`](../../examples/squad-config.json) into `.squad/config.json`, and appends [`examples/squad-routing.md`](../../examples/squad-routing.md) to `.squad/routing.md`. Its guards: it stops if `squad` or `jq` is missing, refuses a repository that already has `.squad/`, and skips the routing append when the section is already present.

Prefer manual? From the new repository:

```bash
squad init --client opencode
jq -s '.[0] * .[1]' .squad/config.json \
  ~/code/spicyarch/agentic-engineering/examples/squad-config.json \
  > .squad/config.json.tmp && mv .squad/config.json.tmp .squad/config.json
printf '\n' >> .squad/routing.md
cat ~/code/spicyarch/agentic-engineering/examples/squad-routing.md >> .squad/routing.md
squad doctor
```

## 2. Invoke `/grill-with-docs`

Type it in an OpenCode session in the new repo — the skill is user-invoked; the agent does not start it on its own:

```
/grill-with-docs
```

It orchestrates two other skills: `grilling` (the interview) and `domain-modeling` (the docs it writes). Describe the project in a sentence or two, and the interview starts.

## 3. Answer the interview rounds

What to expect, round by round:

- It maps your plan as a decision tree and works it in rounds. Each round asks every unsettled decision whose prerequisites are already settled — the "frontier" — as a numbered list, each question with a recommended answer. It waits for your answers before the next round. Questions are worded so "yes" accepts the recommendation.
- Facts are researched by subagents with fresh context; decisions are yours.
- While you answer, it creates docs inline, lazily: `GLOSSARY.md` at the repo root, updated the moment a term is resolved rather than in a batch at the end, and `docs/adr/` with sequential numbering (`0001-slug.md`, `0002-slug.md`). An ADR is written only when the decision is hard to reverse, surprising without context, or the result of a real trade-off.

Glossary and ADR layout, including multi-context repos: [Domain docs](../agents/domain.md).

## 4. Confirm shared understanding

Confirm shared understanding: say so, or name what is still unsettled. It will not act until you do. The session ends when the frontier is empty — no unsettled decision whose prerequisites are settled remains.

## 5. Synthesize `SPEC.md`

Synthesize a `SPEC.md` at the repo root from the interview, so the handoff names one file next to the glossary and the ADRs.

> **Difference from upstream:** upstream's `/to-spec` instead publishes the specification to the issue tracker labeled `ready-for-agent`. This repo synthesizes `SPEC.md` at the repo root instead.

## 6. Hand off to Squad

Open a session in the repo, select the **Squad** agent in the session picker (not the default orchestrator), then give the coordinator this phrase, exactly:

> Read GLOSSARY.md, docs/adr/, and SPEC.md, to have multi-agent implement the specification.

The Squad coordinator casts a team of Squad agents from that scope and implements the specification.
