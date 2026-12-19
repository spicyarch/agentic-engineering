---
name: adhd-docs
description: Multi-model documentation council that makes markdown public-ready and ADHD-readable. Use for "review the docs", "adhd-docs", "documentation review", "docs council", "critique the README/blog", or "ready to publish". Two parallel frontier reviews, apply fixes, then a Claude Haiku final gate for Diátaxis and ADHD readability, ending with a per-subagent cost table.
---

Run a documentation council: parallel model reviews, one consolidated change set, a Claude Haiku final gate, and a cost report. The council's product is a merged change list, not three opinions.

## Scope

1. Collect the target markdown files: README, blog posts and index, auxiliary guides (for example `docs/agents/`, `docs/research/`, `examples/` explainers).
2. Exclude private and ignored files — check `.gitignore` first and never include ignored paths in a review.
3. Confirm the file list in one line before spawning.

## Phase 1 — two parallel reviews (read-only)

Spawn both subagents in the same turn. Neither edits files; both read only the agreed list and return prioritized findings as P0 (must-fix before public) / P1 / P2, each with file, location, the problem, and a concrete one-line fix. No praise padding.

**Structure review** — `architect` (its configured frontier model). Lens:

- Diátaxis placement: tutorials (learn), how-to guides (do), reference (look up), explanation (understand). Landing pages and narratives stay high-level; name which sections move to which typed deep dive.
- Redundancy audit: every fact stated in more than one file, with a proposed single source of truth.
- Section order and flow within each document.
- Factual consistency across files; flag stale claims (date-stamped historical sections may keep old facts if labeled).

**Flow review** — `general` with `openrouter/~openai/gpt-sol-latest`. Lens:

- Cold read as a newcomer: where the thread is lost, jargon unexplained, "why do I care".
- Cross-document repetition — quote the repeated phrases.
- Tone drift: AI-ish phrasing, hedging, disclaimers, meta-commentary.
- Terminology consistency and dead weight.

## Phase 2 — consolidate and apply

Merge both reports into one change set. Resolve contradictions by rank: user-stated preference, then safety, then the better-cited finding. Never average two critiques into vagueness. Implement the change set.

## Phase 3 — Claude Haiku final gate

Spawn `general` with `openrouter/anthropic/claude-haiku-5.5` over the files as they now stand. It is the last reviewer and has wording authority: it may require rewrites, and required changes are applied before the work is done. Its prompt carries both standards:

- **ADHD readability:** working memory is small, so nothing important may live only "several paragraphs above"; every instructional doc makes the next action obvious, small, and doable now; vague effort words fail; lists over five items are grouped; flag preambles, recap closers, empty hedges, idioms, prose walls, and buried next actions. Skim test per doc — headings plus first lines plus the last line must yield (a) the next action and (b) the purpose — report PASS or FAIL per file.
- **Diátaxis:** each doc is one type (tutorial, how-to, reference, explanation); landing pages and narratives stay high-level; detail lives in typed deep dives with working links.

## Phase 4 — validate, ship, report costs

1. Validate: local links resolve, JSON parses, `git diff --check` is clean, word counts for rewritten pages.
2. Commit and push only if the task authorized it; otherwise stop after validation.
3. Cost table: for every subagent spawned, retrieve its session record with `opencode api get /api/session/<sessionID>` and report one row per task — task, agent, actual model, input/output/reasoning tokens, cache read/write, cost, outcome — plus a totals row. Costs come from session records, never from the subagent's own estimate. Ballpark before spawning, on request: frontier reviews run roughly $0.10–0.50 each at this repo's size; the Haiku gate costs cents.
