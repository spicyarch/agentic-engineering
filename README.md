# Agentic Engineering

Personal setup for agentic software engineering with [OpenCode](https://opencode.ai/) and [Squad](https://github.com/github/squad): cost-optimized model routing, automatic rate-limit fallback, and a one-command bootstrap for new projects. The [blog](docs/blog/index.md) tells the story; this README is the current setup.

## One-time global setup

1. Install OpenCode 2 (Desktop + CLI), then connect **OpenCode Go** and **OpenRouter** in Settings → Providers.
2. Merge [`examples/opencode.json`](examples/opencode.json) into `~/.config/opencode/opencode.json`, keeping unrelated settings. It pins every role, sets new sessions to the `orchestrator` agent, and lists the plugins.
3. Copy [`examples/rate-limit-fallback.json`](examples/rate-limit-fallback.json) to `~/.config/opencode/rate-limit-fallback.json`.
4. Adapt [`examples/AGENTS.md`](examples/AGENTS.md) into `~/.config/opencode/AGENTS.md` and [`orchestrator.md`](.opencode/agents/orchestrator.md) into `~/.config/opencode/agents/orchestrator.md`.

Keep secrets out of configuration with `{env:VARIABLE}` or `{file:path}` substitution. The fallback plugin (`@azumag/opencode-rate-limit-fallback@2.1.2`) is already listed in the example config and installs on startup.

## Start a new project

Requires the `squad` CLI (`npm install -g @bradygaster/squad-cli`) and `jq`.

```bash
git clone https://github.com/spicyarch/agentic-engineering.git ~/code/spicyarch/agentic-engineering
cd ~/code/my-new-project
~/code/spicyarch/agentic-engineering/scripts/new-squad-project.sh .
```

The script initializes Squad, merges the model baselines into `.squad/config.json`, appends the per-spawn routing rules to `.squad/routing.md`, and runs `squad doctor`. It refuses to touch a repository that already has `.squad/`.

Then open OpenCode in the new repo and describe the project in a sentence or two. The Squad coordinator proposes and casts the team from that scope — names and roles fit the project instead of being copied from somewhere else. After that, just work: model routing and fallback are already handled.

## How models are chosen

New sessions start as `orchestrator`, which delegates all tool work to subagents and picks the initial model per task. Direct answers happen only when no tool call is needed.

| Work | Initial model |
| :--- | :--- |
| Repository search, file reading, mechanical edits, docs | `opencode-go/deepseek-v4.1-flash` |
| Routine implementation, debugging, integration, review | `opencode-go/glm-5.4` |
| Architecture proposals, ambiguous system design | `openrouter/~openai/gpt-sol-latest` |
| Difficult reasoning or multimodal work | `opencode-go/glm-5.4#high` |
| Hardest reasoning when GLM-5.4#high falls short | `opencode-go/kimi-k3.1-pro` |
| Critical design, security, release, or code review | `openrouter/anthropic/claude-opus-5.5` |

GLM-5.4 is the baseline: same listed Go price and limits as 5.3, plus image/PDF input.

When a model hits its limit, fallback runs in a fixed order and stops:

```text
Go DeepSeek → Go GLM-5.4 → OpenRouter GLM-5.3 Flash → OpenRouter DeepSeek Flash → full OpenRouter GLM-5.3 → stop
```

- Paid Go models share one allowance across 5-hour, weekly, and monthly meters; switching models does not reset a full meter.
- The chain never cycles. The next real prompt restores the original model.
- GPT Sol, Opus, and Kimi are task escalations outside this chain; they use OpenCode's provider retries.
- Headless `opencode run` does not use model-switching fallback by default.
- The plugin reduces cost but does not cap dollars. Keep the OpenRouter key capped and funded.

## Files

| File | What it demonstrates |
| :--- | :--- |
| [`examples/opencode.json`](examples/opencode.json) | Global V2 config: role pins, `default_agent`, Context7 MCP, plugins. |
| [`examples/rate-limit-fallback.json`](examples/rate-limit-fallback.json) | The fallback chain above. |
| [`examples/squad-config.json`](examples/squad-config.json) | Squad baselines merged into every new repo. |
| [`examples/squad-routing.md`](examples/squad-routing.md) | Per-spawn task-to-model rules appended to each repo's `.squad/routing.md`. |
| [`scripts/new-squad-project.sh`](scripts/new-squad-project.sh) | The new-project bootstrap. |
| [`examples/AGENTS.md`](examples/AGENTS.md) | Global instructions: communication, delegation, memory, standards. |

## The story

- [001 — Switching from GitHub Copilot Pro+ to an OpenCode Stack](docs/blog/001-switching-from-github-copilot-to-opencode.md)
- [002 — One Week with OpenCode: Cost-Optimized Routing](docs/blog/002-one-week-with-opencode-cost-optimized-routing.md)

## Repository agent setup

This repository has its own [`AGENTS.md`](AGENTS.md), separate from the global example above. It points to the settings in `docs/agents/`:

- [`issue-tracker.md`](docs/agents/issue-tracker.md): GitHub Issues conventions.
- [`triage-labels.md`](docs/agents/triage-labels.md): Canonical triage label mappings.
- [`domain.md`](docs/agents/domain.md): Domain documentation layout and consumer rules.
