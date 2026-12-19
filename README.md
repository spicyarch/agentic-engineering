# Agentic Engineering

My personal configuration and operating rules for agentic software engineering with [OpenCode](https://opencode.ai/).

For background, read [the initial setup post](docs/blog/001-switching-from-github-copilot-to-opencode.md) and [the one-week cost/routing retrospective](docs/blog/002-one-week-with-opencode-cost-optimized-routing.md).

## Examples

These files are adapted from my global OpenCode setup. The instructions example omits personal GitHub account configuration. Use them as reference material rather than drop-in replacements.

| File | What it demonstrates |
| --- | --- |
| [`examples/opencode.json`](examples/opencode.json) | V2 model routing, an architect subagent limited to Markdown edits, Context7 MCP, automatic updates, todos, and plugins. |
| [`examples/rate-limit-fallback.json`](examples/rate-limit-fallback.json) | Finite Go-to-OpenRouter failover with cheap paid models before full retail GLM and no cycling. |
| [`examples/squad-config.json`](examples/squad-config.json) | Repository-level Squad model baselines: GLM-5.4 default, DeepSeek Scribe. |
| [`examples/squad-routing.md`](examples/squad-routing.md) | Per-spawn task-to-model escalation rules appended to each repo's `.squad/routing.md`. |
| [`scripts/new-squad-project.sh`](scripts/new-squad-project.sh) | One-command new-repo bootstrap: Squad init, baseline merge, routing rules, doctor check. |
| [`examples/AGENTS.md`](examples/AGENTS.md) | Communication preferences, orchestration and delegation, shared memory, and development standards. |

## Model routing

[`examples/opencode.json`](examples/opencode.json) maps each role to a model. New sessions default to `orchestrator`, which selects the initial subagent model from the task; plain `build` remains a static GLM-5.4 session when selected directly.

| Role | Model | Provider | Purpose |
| :--- | :--- | :--- | :--- |
| Root default / `build` | GLM-5.4 | OpenCode Go Plus | Primary implementation; same listed Go price as 5.3, with image/PDF input |
| `orchestrator` | GLM-5.4 | OpenCode Go Plus | Parallel coordination; pinned separately in [`.opencode/agents/orchestrator.md`](.opencode/agents/orchestrator.md) |
| `title` | DeepSeek V4.1 Flash | OpenCode Go Plus | Session titles; replaces deprecated `small_model` |
| `explore` | DeepSeek V4.1 Flash | OpenCode Go Plus | Fast grep and file reading |
| `general` | GLM-5.4 | OpenCode Go Plus | Parallel helper tasks |
| `plan` | GPT Sol latest | OpenRouter | Explicit research and planning |
| `architect` | Claude Opus 5.5 | OpenRouter | Explicit deep design and critical review |

Task routing uses GLM-5.4 for normal coding/review/coordination, DeepSeek for exploration and mechanical work, GPT Sol for architecture proposals, Opus for critical review, and GLM-5.4 at high effort for difficult reasoning or multimodal work. Kimi stays reserved for the hardest reasoning when GLM-5.4 at high effort falls short. Fallback is separate: Go DeepSeek → Go GLM-5.4 → OpenRouter GLM-5.3 Flash → OpenRouter DeepSeek Flash → full OpenRouter GLM-5.3, then stop. Paid retail GLM is automatic; the chain never cycles. GPT Sol, Opus, and Kimi spawns use provider retries rather than this generic chain.

The plugin supports child sessions and leaves unlisted models alone. Headless `opencode run` does not use model-switching fallback by default. Squad uses the same baselines, with Go DeepSeek for Scribe and per-spawn task escalation recorded in each repository's routing guidance.

## Adapt the examples

1. Clone this repository once; it is the golden source for every new project.
2. Merge `examples/opencode.json` into `~/.config/opencode/opencode.json`, copy `examples/rate-limit-fallback.json` to `~/.config/opencode/rate-limit-fallback.json`, and adapt `~/.config/opencode/AGENTS.md` and the orchestrator's model pin.
3. For each new repository, run [`scripts/new-squad-project.sh <target-dir>`](scripts/new-squad-project.sh). It initializes Squad, merges the model baselines, appends the per-spawn routing rules, and runs `squad doctor`.
4. Team casting is scope-driven: describe the project in the first Squad session and the coordinator proposes and casts names and roles for that project. `agentModelOverrides` keys must match the cast names that result; `scribe` is the only built-in guaranteed to exist.

OpenCode combines global configuration and instructions with project-specific files. See the [configuration docs](https://opencode.ai/docs/config) and [instructions docs](https://opencode.ai/docs/instructions) for discovery and precedence. Existing sessions retain their selected model; start a new session after changing model pins.

The examples contain no credentials. Keep secrets out of configuration by using OpenCode's `{env:VARIABLE_NAME}` or `{file:path/to/file}` substitution.

## Repository agent setup

This repository has its own [`AGENTS.md`](AGENTS.md), separate from the global example above. It points to the settings in `docs/agents/`:

- [`issue-tracker.md`](docs/agents/issue-tracker.md): GitHub Issues conventions.
- [`triage-labels.md`](docs/agents/triage-labels.md): Canonical triage label mappings.
- [`domain.md`](docs/agents/domain.md): Domain documentation layout and consumer rules.
