# Agentic Engineering

My personal configuration and operating rules for agentic software engineering with [OpenCode](https://opencode.ai/).

## Examples

These files are adapted from my global OpenCode setup. The instructions example omits personal GitHub account configuration. Use them as reference material rather than a drop-in configuration.

| File | What it demonstrates |
| --- | --- |
| [`examples/opencode.json`](examples/opencode.json) | Default and small-model selection, per-agent model routing, an architect subagent with `write` and `edit` disabled, Context7 MCP integration, automatic updates, and an ADHD-oriented plugin. |
| [`examples/AGENTS.md`](examples/AGENTS.md) | Communication preferences, orchestration and delegation, shared memory, and development standards. |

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
