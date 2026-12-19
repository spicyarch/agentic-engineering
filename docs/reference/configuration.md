# Configuration reference

What each config file does, where it deploys, and what not to put in it.

## `opencode.json` — global OpenCode

Deploy to `~/.config/opencode/opencode.json`; source of truth is [`examples/opencode.json`](../../examples/opencode.json).

- `model` and `default_agent: "orchestrator"`: new sessions start on GLM-5.4 as the orchestrator.
- `agents.<role>.model`: per-role pins — build/general/orchestrator GLM-5.4, explore/title DeepSeek, plan GPT Sol, architect Opus.
- `agents.architect.permissions`: Markdown-only edits (deny `*`, allow `*.md`).
- `plugins`: `i-have-adhd` (personal, remove if unwanted) and `@azumag/opencode-rate-limit-fallback@2.1.2` — pin exactly; npm `latest` resolves to the incompatible V1 line.
- `experimental.todo: true` enables the `todowrite` tool.

Do not reintroduce: `small_model` (deprecated — use `agents.title.model`) or V1 `tools.write` / `tools.edit` blocks (use `permissions`).

## `rate-limit-fallback.json` — global OpenCode

Deploy to `~/.config/opencode/rate-limit-fallback.json`; source of truth is [`examples/rate-limit-fallback.json`](../../examples/rate-limit-fallback.json).

1. Set a hard cap on the dedicated OpenRouter key first — the plugin is not a spending cap.
2. Keys that matter: `fallbackMode: "stop"`, `otherModels: "ignore"`, `enableSubagentFallback: true`, and the ordered `fallbackModels`.
3. After editing, run `/reload`; the V2 entry point reads the file at setup.

Behavior and limits: [Model routing and fallback](../explanation/model-routing-and-fallback.md). Headless `opencode run` has no model-switching fallback by default.

## `.squad/config.json` — per repository

Merged by the bootstrap script from [`examples/squad-config.json`](../../examples/squad-config.json).

- `defaultModel: opencode-go/glm-5.4` covers every cast member without an override.
- `agentModelOverrides.scribe: opencode-go/deepseek-v4.1-flash`: Scribe is a built-in, so this key applies in every repository.
- Other override keys must match the actual lowercase cast names the coordinator created. Generic job titles (`lead`, `backend`, `tester`) do nothing for a named cast.
- Skip `modelProfile: "economy"`: `defaultModel` outranks task-aware profiles, so it would be dead configuration.

## `.squad/routing.md` — per repository

The script appends [`examples/squad-routing.md`](../../examples/squad-routing.md) when the section is missing. It is user-owned guidance the coordinator follows per spawn. Do not edit Squad's generated `model-selection-reference.md`; put project-specific routing in `routing.md`.
