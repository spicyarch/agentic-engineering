# Agentic Engineering

Personal setup for agentic software engineering with [OpenCode](https://opencode.ai/) and [Squad](https://github.com/github/squad): cost-optimized task-based model selection with automatic rate-limit fallback, and an interview-driven bootstrap for new projects. Routing (task-based model selection) means: choose a model for each task. Automatic fallback means: switch to another model when requests fail.

To adopt this setup, start with [Quick start](#quick-start) below. To understand the trade-offs, read [Model routing and fallback](docs/explanation/model-routing-and-fallback.md).

The [blog](docs/blog/index.md) tells the story; this README is the current setup.

## Quick start

1. [Set up OpenCode globally](docs/how-to/set-up-opencode-globally.md): connect **OpenCode Go**, add a capped OpenRouter key with Zero Data Retention, and copy the example configs into `~/.config/opencode/`.
2. Verify with `opencode models`.
3. Open a session and describe your first task.

## How routing works

Routing is instruction-driven: the task table guides what gets spawned with which model, and nothing enforces it. The request flow:

1. You describe a task.
2. The OpenCode orchestrator delegates tool work to subagents and acts directly only for trivial conversational answers. It reads the [task table](.opencode/agents/orchestrator.md) and spawns each subagent with a task-selected model: GLM-5.4 for routine coding, DeepSeek Flash for search and mechanical work, GPT Sol for architecture, Opus for critical review, and Kimi only beyond GLM-5.4 at high effort.
3. If a request hits a rate limit, the fallback chain in `rate-limit-fallback.json` (automatic) switches models: subscription first, then cheap OpenRouter models, then full retail GLM — and stops.
4. In Squad repos, the Squad coordinator — generated into the repo by `squad init` — casts a team of Squad agents from the project's scope ("cast" is Squad's own term) and applies an equivalent table plus its own fallback layer.

Why this order, and what the fallback does not do: [Model routing and fallback](docs/explanation/model-routing-and-fallback.md).

The [OpenCode task table](.opencode/agents/orchestrator.md) is the source of truth; [`squad-routing.md`](examples/squad-routing.md) is equivalent, adapted for Squad. The known deltas between the two tables are documented in the [Configuration reference](docs/reference/configuration.md), which also explains every config file and key.

## Privacy

Goal: route frontier work through providers covered by zero-data-retention agreements, and keep fallback on the cheapest tiers that preserve that.

- Frontier spawns (GPT Sol, Opus) and the OpenRouter fallback tiers run on a dedicated OpenRouter key with Zero Data Retention enabled.
- The Go fallback tiers — `opencode-go/deepseek-v4.1-flash` and `opencode-go/glm-5.4` — use Go models listed at 0-day retention. Other Go models vary: some keep requests 30–55 days for abuse monitoring.
- DeepSeek's Go ZDR agreement expires 2026-12-31; re-check the Go privacy table after that date. DeepSeek Flash is the explore/title pin, the Scribe override, and fallback #1.

Details, the per-model retention table, and upstream terms: the [Go Plus privacy story (source-reviewed)](docs/research/001-opencode-go-plus-privacy.md).

## Start a new project

Bootstrap a new repo with an interview that produces `GLOSSARY.md`, sequential ADRs, and a `SPEC.md` before any code: [Bootstrap a new project](docs/how-to/bootstrap-a-new-project.md). It needs the global setup above, the `squad` CLI, and `jq`.

## Docs map

- [docs/how-to/](docs/how-to/set-up-opencode-globally.md): do a task — set up OpenCode globally, bootstrap a project.
- [docs/explanation/](docs/explanation/model-routing-and-fallback.md): understand the trade-offs.
- [docs/reference/](docs/reference/configuration.md): look up every config file and key.
- [docs/blog/](docs/blog/index.md): narrative.
- [examples/](examples/opencode.json): copyable configs.

## For contributors

This repository has its own [`AGENTS.md`](AGENTS.md), separate from the global example in `examples/`: issue-tracker conventions, triage-state labels, and domain-doc rules start there.
