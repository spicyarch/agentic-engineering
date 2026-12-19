# Agentic Engineering

Personal setup for agentic software engineering with [OpenCode](https://opencode.ai/) and [Squad](https://github.com/github/squad): cost-optimized model routing, automatic rate-limit fallback, and a one-command bootstrap for new projects. The [blog](docs/blog/index.md) tells the story; this README is the current setup.

Setup comes in two layers. **OpenCode files** live in `~/.config/opencode` and apply to every project: `opencode.json` (role pins, plugins, MCP), `AGENTS.md` (instructions), `agents/orchestrator.md` (the orchestrator agent), and `rate-limit-fallback.json` (failover). **Squad files** live in each repository's `.squad/` and are generated per project: `config.json` (model baselines) and `routing.md` (per-spawn task rules). Global and project settings merge, and project wins. Existing sessions keep their selected model, so start a new session after changing model pins.

## One-time global setup

1. Install OpenCode 2 (Desktop + CLI), then connect **OpenCode Go** and **OpenRouter** in Settings → Providers.
2. Merge [`examples/opencode.json`](examples/opencode.json) into `~/.config/opencode/opencode.json`, keeping unrelated settings. It pins every role, sets new sessions to the `orchestrator` agent, and lists the plugins.
3. Copy [`examples/rate-limit-fallback.json`](examples/rate-limit-fallback.json) to `~/.config/opencode/rate-limit-fallback.json`.
4. Adapt [`examples/AGENTS.md`](examples/AGENTS.md) into `~/.config/opencode/AGENTS.md` and [`orchestrator.md`](.opencode/agents/orchestrator.md) into `~/.config/opencode/agents/orchestrator.md`.

Keep secrets out of configuration with `{env:VARIABLE}` or `{file:path}` substitution. The fallback plugin (`@azumag/opencode-rate-limit-fallback@2.1.2`) is listed in the example config and installs on startup.

## Start a new project

Requires the `squad` CLI (`npm install -g @bradygaster/squad-cli`) and `jq`.

```bash
git clone https://github.com/spicyarch/agentic-engineering.git ~/code/spicyarch/agentic-engineering
cd ~/code/my-new-project
~/code/spicyarch/agentic-engineering/scripts/new-squad-project.sh .
```

Then open OpenCode in the new repo and describe the project in a sentence or two. The Squad coordinator proposes and casts the team from that scope — names and roles fit the project. After that, just work: routing and fallback are already handled.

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

The script is exactly this plus one guard: it refuses to run where `.squad/` already exists.

## Model routing

New sessions start as `orchestrator`, which delegates all tool work to subagents and picks the initial model per task. Direct answers happen only when no tool call is needed.

| Work | Initial model |
| :--- | :--- |
| Repository search, file reading, mechanical edits, docs | `opencode-go/deepseek-v4.1-flash` |
| Routine implementation, debugging, integration, review | `opencode-go/glm-5.4` |
| Architecture proposals, ambiguous system design | `openrouter/~openai/gpt-sol-latest` |
| Difficult reasoning or multimodal work | `opencode-go/glm-5.4#high` |
| Hardest reasoning when GLM-5.4#high falls short | `opencode-go/kimi-k3.1-pro` |
| Critical design, security, release, or code review | `openrouter/anthropic/claude-opus-5.5` |

When a model hits its limit, fallback runs in a fixed order and stops:

```text
Go DeepSeek → Go GLM-5.4 → OpenRouter GLM-5.3 Flash → OpenRouter DeepSeek Flash → full OpenRouter GLM-5.3 → stop
```

- Paid Go models share one allowance across 5-hour, weekly, and monthly meters; switching models does not reset a full meter.
- The chain never cycles; the next real prompt restores the original model.
- GPT Sol, Opus, and Kimi are task escalations outside this chain.
- Headless `opencode run` does not use model-switching fallback by default.
- The plugin reduces cost but does not cap dollars. Keep the OpenRouter key capped and funded.

## Files

**OpenCode — global, in `~/.config/opencode`:**

| Example | Deploy to | Purpose |
| :--- | :--- | :--- |
| [`opencode.json`](examples/opencode.json) | `opencode.json` | Role pins, `default_agent`, Context7 MCP, plugins, todos. |
| [`rate-limit-fallback.json`](examples/rate-limit-fallback.json) | `rate-limit-fallback.json` | The fallback chain, read by the plugin. |
| [`AGENTS.md`](examples/AGENTS.md) | `AGENTS.md` | Instructions loaded into every session. |
| [`orchestrator.md`](.opencode/agents/orchestrator.md) | `agents/orchestrator.md` | Orchestrator agent: spawn policy, task table, delegation metrics. |

**Squad — per repository, in `<repo>/.squad/`:**

| Example | Deploy to | Purpose |
| :--- | :--- | :--- |
| [`squad-config.json`](examples/squad-config.json) | `config.json` (merged) | Model baselines: GLM-5.4 default, DeepSeek Scribe. |
| [`squad-routing.md`](examples/squad-routing.md) | Appended to `routing.md` | Per-spawn task-to-model escalation rules. |

The `examples/*.md` guides explain each file in more detail; the JSON files and the script are the deployable source.

## The story

- [001 — Switching from GitHub Copilot Pro+ to an OpenCode Stack](docs/blog/001-switching-from-github-copilot-to-opencode.md)
- [002 — One Week with OpenCode: Cost-Optimized Routing](docs/blog/002-one-week-with-opencode-cost-optimized-routing.md)

## Repository agent setup

This repository has its own [`AGENTS.md`](AGENTS.md), separate from the global example above. It points to the settings in `docs/agents/`:

- [`issue-tracker.md`](docs/agents/issue-tracker.md): GitHub Issues conventions.
- [`triage-labels.md`](docs/agents/triage-labels.md): Canonical triage label mappings.
- [`domain.md`](docs/agents/domain.md): Domain documentation layout and consumer rules.
