# Agentic Engineering

My personal configuration and operating rules for agentic software engineering with [OpenCode](https://opencode.ai/).

For background on why this setup exists, read the first blog post: [Switching from GitHub Copilot Pro+ with Copilot Fusion to an OpenCode Stack](docs/blog/001-switching-from-github-copilot-to-opencode.md).

## Examples

These files are adapted from my global OpenCode setup. The instructions example omits personal GitHub account configuration. Use them as reference material rather than a drop-in configuration.

| File | What it demonstrates |
| --- | --- |
| [`examples/opencode.json`](examples/opencode.json) | V2 configuration: default and title-agent model selection, per-agent model routing, an architect subagent whose editing tools are limited to Markdown files, Context7 MCP integration, automatic updates, the experimental todo tool, and an ADHD-oriented plugin. |
| [`examples/AGENTS.md`](examples/AGENTS.md) | Communication preferences, orchestration and delegation, shared memory, and development standards. |

### Model routing

[`examples/opencode.json`](examples/opencode.json) maps each role to a model:

| Role | Model | Provider | Purpose |
| :--- | :--- | :--- | :--- |
| `title` | DeepSeek V4.1 Flash | OpenCode Go Plus | Session title generation (replaces the deprecated `small_model`) |
| `plan` | GPT Sol latest (`gpt-sol-latest`) | OpenRouter | Daily research and architecture |
| `build` | Kimi K3.1 Pro | OpenCode Go Plus | Primary implementation |
| `explore` | DeepSeek V4.1 Flash | OpenCode Go Plus | Fast grep and file reading |
| `general` | GLM-5.3 | OpenCode Go Plus | Parallel helper tasks |
| `@architect` | Claude Opus 5.5 | OpenRouter | On-demand sub-agent for deep design and PR review; editing tools limited to Markdown files |

## Adapt the examples

1. Review the model choices and plugin, then adapt the instructions to your preferences.
2. Merge the desired configuration into `~/.config/opencode/opencode.json`.
3. Adapt the global instructions in `~/.config/opencode/AGENTS.md`.

OpenCode combines global configuration and instructions with project-specific files. See the [configuration docs](https://opencode.ai/docs/config) and [instructions docs](https://opencode.ai/docs/instructions) for discovery and precedence.

The examples contain no credentials. Keep secrets out of configuration by using OpenCode's `{env:VARIABLE_NAME}` or `{file:path/to/file}` substitution.

## Repository agent setup

This repository has its own [`AGENTS.md`](AGENTS.md), separate from the global example above. It points to the settings in `docs/agents/`:

- [`issue-tracker.md`](docs/agents/issue-tracker.md): GitHub Issues conventions.
- [`triage-labels.md`](docs/agents/triage-labels.md): Canonical triage label mappings.
- [`domain.md`](docs/agents/domain.md): Domain documentation layout and consumer rules.
