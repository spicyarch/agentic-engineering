# Set up OpenCode globally

One-time setup for `~/.config/opencode`. About 20 minutes.

It produces two layers: global OpenCode (`opencode.json`, `AGENTS.md`, `agents/orchestrator.md`, `rate-limit-fallback.json`) and per-repo Squad config (`.squad/`), which [Bootstrap a new project](bootstrap-a-new-project.md) creates. Project settings win over global ones. Existing sessions keep their selected model: after changing a model pin, start a new session.

## Prerequisites

- OpenCode 2 (Desktop + CLI)
- An [OpenRouter](https://openrouter.ai/) account for frontier models

## 1. Connect providers

Install OpenCode 2, then connect **OpenCode Go** and **OpenRouter** in Settings → Providers. Create a dedicated OpenRouter key with Zero Data Retention enabled, and set a spend cap on that key — the fallback plugin is not a spending cap.

## 2. Merge the global config

Merge [`examples/opencode.json`](../../examples/opencode.json) into `~/.config/opencode/opencode.json`, keeping unrelated settings. It sets new sessions to the `orchestrator` agent and lists the plugins. What each key does: [Configuration reference](../reference/configuration.md).

## 3. Add the fallback chain

Copy [`examples/rate-limit-fallback.json`](../../examples/rate-limit-fallback.json) to `~/.config/opencode/rate-limit-fallback.json`. After editing, run `/reload`; the plugin reads the file at setup.

## 4. Copy the global instructions and the orchestrator

Copy [`examples/AGENTS.md`](../../examples/AGENTS.md) to `~/.config/opencode/AGENTS.md` and delete the lines you don't use. Copy [`orchestrator.md`](../../.opencode/agents/orchestrator.md) to `~/.config/opencode/agents/orchestrator.md` — this repo runs its own copy at `.opencode/agents/orchestrator.md`, so keep both in sync.

## 5. Verify

Run `opencode models` and check that every slug in your config resolves — unknown slugs silently fall back to the default model. Then start a new session.

## Dependencies

The merged `opencode.json` installs most of this itself:

- Plugin: `i-have-adhd` (`github:ayghri/i-have-adhd`, in the `plugins` list) — personal; remove it if unwanted.
- MCP: Context7 (`mcp.context7.com/mcp`, in the `mcp` block).

Not installed by the config — add them yourself:

- Skill: `code-review`, for reviewing substantial changes.
- Skills: `grilling`, `domain-modeling`, and `grill-with-docs`, from [github.com/mattpocock/skills](https://github.com/mattpocock/skills) — used by [Bootstrap a new project](bootstrap-a-new-project.md).

Next: start a new session and describe your first task, or [bootstrap a new project](bootstrap-a-new-project.md).
