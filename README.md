# Agentic Engineering

Personal setup for agentic software engineering with [OpenCode](https://opencode.ai/) and [Squad](https://github.com/github/squad): cost-optimized model routing, automatic rate-limit fallback, and a one-command bootstrap for new projects. The [blog](docs/blog/index.md) tells the story; this README is the current setup.

Setup comes in two layers:

| Layer | Location | Files |
| :--- | :--- | :--- |
| OpenCode (global) | `~/.config/opencode` | `opencode.json` (role pins, plugins), `AGENTS.md`, `agents/orchestrator.md`, `rate-limit-fallback.json` |
| Squad (per repo) | `<repo>/.squad/` | `config.json` (model baselines), `routing.md` (per-spawn task rules) |

Project settings win over global ones. Existing sessions keep their selected model: after changing a model pin, start a new session.

Two agents do the routing. The **OpenCode orchestrator** — a custom primary agent — delegates all tool work to subagents and picks each subagent's model from the task. The **Squad coordinator** — generated into each repo by `squad init` — casts a team of specialists from the project's scope and routes work to them. In Squad repos, both apply the same task-to-model table.

## One-time global setup

1. Install OpenCode 2 (Desktop + CLI), then connect **OpenCode Go** and **OpenRouter** in Settings → Providers. Create a dedicated, capped OpenRouter key with Zero Data Retention enabled — [why](docs/research/001-opencode-go-plus-privacy.md).
2. Merge [`examples/opencode.json`](examples/opencode.json) into `~/.config/opencode/opencode.json`, keeping unrelated settings. It sets new sessions to the `orchestrator` agent and lists the plugins; `i-have-adhd` is personal — remove it if unwanted.
3. Copy [`examples/rate-limit-fallback.json`](examples/rate-limit-fallback.json) to `~/.config/opencode/rate-limit-fallback.json`.
4. Copy [`examples/AGENTS.md`](examples/AGENTS.md) to `~/.config/opencode/AGENTS.md` and delete the lines you don't use. Copy [`orchestrator.md`](.opencode/agents/orchestrator.md) to `~/.config/opencode/agents/orchestrator.md` — this repo runs its own copy at `.opencode/agents/orchestrator.md`, so keep both in sync.
5. Verify: `opencode models` resolves every slug in your config — unknown slugs silently fall back to the default model — then start a new session.

## Start a new project

Needs the one-time setup above, the `squad` CLI (`npm install -g @bradygaster/squad-cli`), and `jq`.

```bash
git clone https://github.com/spicyarch/agentic-engineering.git ~/code/spicyarch/agentic-engineering
cd ~/code/my-new-project
~/code/spicyarch/agentic-engineering/scripts/new-squad-project.sh .
```

Then open OpenCode in the new repo and describe the project in a sentence or two. The Squad coordinator casts the team from that scope — names and roles fit the project instead of being copied from somewhere else. After that, just work: routing and fallback are already handled.

### What the script runs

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

The script runs exactly these commands plus guards: it stops if `squad` or `jq` is missing, refuses a repository that already has `.squad/`, and skips the routing append when the section is already present.

## How routing works

The [task table](.opencode/agents/orchestrator.md) — the source of truth, synced into [`squad-routing.md`](examples/squad-routing.md) for Squad repos — maps work to an initial model: GLM-5.4 for routine coding, DeepSeek Flash for search and mechanical work, GPT Sol for architecture, Opus for critical review, and Kimi only beyond GLM-5.4 at high effort. When a model hits its limit, fallback runs a fixed chain — subscription first, then cheap OpenRouter, then full retail GLM — and stops.

Why it is ordered this way, and what the fallback does not do: [Model routing and fallback](docs/explanation/model-routing-and-fallback.md).

## Privacy

Frontier work and fallback run through OpenRouter with Zero Data Retention enabled. Go model retention varies per model — some keep requests 30–55 days. [Research note](docs/research/001-opencode-go-plus-privacy.md).

## For contributors and agents working on this repo

This repository has its own [`AGENTS.md`](AGENTS.md), separate from the global example in `examples/`. It points to the settings in `docs/agents/`:

- [`issue-tracker.md`](docs/agents/issue-tracker.md): GitHub Issues conventions.
- [`triage-labels.md`](docs/agents/triage-labels.md): Canonical triage label mappings.
- [`domain.md`](docs/agents/domain.md): Domain documentation layout and consumer rules.

Documentation changes go through the [doc-council skill](.opencode/skills/doc-council/SKILL.md): parallel model reviews, one change set, a Claude Haiku final gate for Diátaxis and ADHD readability, and a per-subagent cost report.
