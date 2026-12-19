# Configuration reference

What each config file does, where it deploys, and what not to put in it.

## Key to the examples

- **Cast member**: a Squad-configured agent — the coordinator casts specialists from the project's scope. "Cast" is Squad's own term.
- **Scribe**: Squad's built-in note-taker agent; it merges recorded decisions.
- **`#high`**: model-effort suffix. `GLM-5.4#high` is the same model running at high reasoning effort.
- Why these pairings: [Model routing and fallback](../explanation/model-routing-and-fallback.md).

## `opencode.json` — global OpenCode

Deploy to `~/.config/opencode/opencode.json`; source of truth is [`examples/opencode.json`](../../examples/opencode.json).

- `model` and `default_agent: "orchestrator"`: new sessions start on GLM-5.4 as the orchestrator.
- `agents.<role>.model`: per-role pins — build/general/orchestrator GLM-5.4, explore/title DeepSeek, plan GPT Sol, architect Opus.
- `agents.architect.permissions`: Markdown-only edits (deny `*`, allow `*.md`).
- `update: "auto"`: install OpenCode updates automatically; with the key omitted, OpenCode only notifies (`"notify"` is the default).
- `mcp.servers.context7`: remote MCP server for current library documentation — `{ "type": "remote", "url": "https://mcp.context7.com/mcp" }`.
- `plugins`: `i-have-adhd` (personal, remove if unwanted) and `@azumag/opencode-rate-limit-fallback@2.1.2` — pin exactly; npm `latest` resolves to the incompatible V1 line.
- `experimental.todo: true` enables the `todowrite` tool.

Do not reintroduce: `small_model` (deprecated — use `agents.title.model`) or V1 `tools.write` / `tools.edit` blocks (use `permissions`).

## `AGENTS.md` — global agent instructions

Deploy to `~/.config/opencode/AGENTS.md`; source of truth is [`examples/AGENTS.md`](../../examples/AGENTS.md), a template you trim to what applies to you.

Loaded into every session, it sets communication style, the delegation-first working model, shared memory, and development standards, e.g.:

```markdown
- Ask clarifying questions when needed. First investigate anything the available context or tools can answer.
```

Project repos keep their own `AGENTS.md` (this repo: [`AGENTS.md`](../../AGENTS.md)); global and project instructions both apply.

## `agents/orchestrator.md` — orchestrator agent definition

Global deploy: `~/.config/opencode/agents/orchestrator.md`; source of truth is [`.opencode/agents/orchestrator.md`](../../.opencode/agents/orchestrator.md). This repo also runs a project copy — keep both in sync.

The orchestrator is a custom primary agent that delegates tool work to subagents and acts directly only for trivial conversational answers. It picks each subagent's initial model from the task table and records delegation metrics.

```markdown
---
description: Coordinates specialist agents, routes work by task type, and integrates verified results
mode: primary
model: opencode-go/glm-5.4
---
```

## `rate-limit-fallback.json` — global OpenCode

Deploy to `~/.config/opencode/rate-limit-fallback.json`; source of truth is [`examples/rate-limit-fallback.json`](../../examples/rate-limit-fallback.json).

1. The plugin is not a spending cap — set the dedicated OpenRouter key's cap during setup. Why: [Model routing and fallback](../explanation/model-routing-and-fallback.md); how: [Set up OpenCode globally](../how-to/set-up-opencode-globally.md).
2. Keys that matter: `fallbackMode: "stop"`, `otherModels: "ignore"`, `enableSubagentFallback: true`, and the ordered `fallbackModels`.
3. After editing, run `/reload`; the V2 entry point reads the file at setup.

**Canonical statement — headless runs:** Headless `opencode run` has no model-switching fallback by default; the plugin's chain applies to interactive sessions. Other pages link here for this fact instead of restating it.

Behavior and limits: [Model routing and fallback](../explanation/model-routing-and-fallback.md).

## `.squad/config.json` — per repository

Merged by the bootstrap script from [`examples/squad-config.json`](../../examples/squad-config.json).

- `defaultModel: opencode-go/glm-5.4` covers every cast member without an override.
- `agentModelOverrides.scribe: opencode-go/deepseek-v4.1-flash`: Scribe is a built-in, so this key applies in every repository.
- Other override keys must match the actual lowercase cast names the coordinator created. Generic job titles (`lead`, `backend`, `tester`) do nothing for a named cast.
- Skip `modelProfile: "economy"`: `defaultModel` outranks task-aware profiles, so it would be dead configuration.

## `.squad/routing.md` — per repository

The script appends [`examples/squad-routing.md`](../../examples/squad-routing.md) when the section is missing. It is user-owned guidance the coordinator follows per spawn. Do not edit Squad's generated `model-selection-reference.md`; put project-specific routing in `routing.md`.

## Routing table deltas (orchestrator vs Squad)

Last synced 2026-12-19. [`examples/squad-routing.md`](../../examples/squad-routing.md) is equivalent to the orchestrator's table in [`.opencode/agents/orchestrator.md`](../../.opencode/agents/orchestrator.md), adapted for Squad. Known deltas:

- No search/file-reading row: the orchestrator routes repository search and file reading to an `explore` subagent, while Squad's cast members do their own discovery.
- The routine row adds "triage, or review": "Routine implementation, debugging, integration, triage, or review" (orchestrator: "Routine implementation, debugging, and integration").
- The Kimi row uses the effort suffix: "Exceptionally hard reasoning where GLM-5.4#high falls short" (orchestrator: "where GLM-5.4 at high effort falls short").
