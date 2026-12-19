# OpenCode V2 global configuration

The deployable source of truth is [`examples/opencode.json`](opencode.json). Merge it into `~/.config/opencode/opencode.json`; preserve unrelated settings.

The root default, `build`, and `general` use `opencode-go/glm-5.4`. New sessions default to `orchestrator`, whose [`task-based routing table`](../.opencode/agents/orchestrator.md) chooses DeepSeek, GLM-5.4 (including high effort), GPT Sol, Opus, and reserved Kimi escalation from the delegated task. The orchestrator's own frontmatter remains on GLM-5.4 for coordination.

Do not reintroduce deprecated `small_model` or V1 `tools.write` / `tools.edit` fields. V2 uses `agents.title.model` and ordered `permissions` rules.

The fallback plugin is configured separately in [`rate-limit-fallback.json`](rate-limit-fallback.json).
