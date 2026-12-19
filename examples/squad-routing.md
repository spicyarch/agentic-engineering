## Model Selection Per Spawn

Appended to `.squad/routing.md` by the bootstrap script; the coordinator reads it before every spawn.

This table is equivalent to the orchestrator's table, adapted for Squad. Key: a **cast member** is a Squad-configured agent ("cast" is Squad's own term for the team), **Scribe** is Squad's built-in note-taker agent, and `#high` marks the same model at high reasoning effort. Definitions and the deltas against the orchestrator's table: [Configuration reference](../docs/reference/configuration.md).

Task-based model selection (shorthand: routing) applies these choices automatically from the task. The persistent config supplies the baseline: GLM-5.4 for normal engineering and review, DeepSeek Flash for Scribe. Pass an explicit per-spawn `model` when a row below applies; it overrides the baseline for that spawn only. Automatic rate-limit fallback is a separate availability concern.

| Task | Initial model |
|------|---------------|
| Routine implementation, debugging, integration, triage, or review | Use the resolved config model |
| Mechanical edits, documentation, or decision merging | `opencode-go/deepseek-v4.1-flash` |
| Architecture proposal or ambiguous cross-system design | `openrouter/~openai/gpt-sol-latest` |
| Difficult reasoning or multimodal work | `opencode-go/glm-5.4#high` |
| Exceptionally hard reasoning where GLM-5.4#high falls short | `opencode-go/kimi-k3.1-pro` |
| Critical design, security, release, or code review | `openrouter/anthropic/claude-opus-5.5` |

GPT Sol, Opus, and Kimi are outside the generic fallback chain and use OpenCode's provider retries. Kimi consumes the Go allowance fastest: escalate to it only after GLM-5.4 at high effort has proven insufficient; multimodal input alone is not a Kimi trigger.

Do not pin GPT Sol or Opus for routine lead and reviewer spawns. Use them only for the matching task, then return to the config baseline on the next spawn.
