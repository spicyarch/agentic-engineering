# GitHub Squad model configuration

The deployable source of truth is [`squad-config.json`](squad-config.json). Merge its model fields into each repository's `.squad/config.json` without overwriting repository-only settings.

The example deliberately keeps routing small:

- `defaultModel` puts normal engineering and review roles on Go GLM-5.4.
- `architect` is an optional Opus override when a roster actually contains that dedicated role.
- `scribe` starts on Go DeepSeek, using subscription allowance before any paid fallback.

Squad override keys are cast names, not job titles. Rename or remove example keys to match `.squad/team.md`; do not add generic `lead`, `backend`, `frontend`, or `tester` entries to a repository whose roster uses different names.

The config supplies baselines, not task-aware selection. Each repository's user-owned `.squad/routing.md` should direct the coordinator to use GPT Sol for architecture proposals, Opus for critical reviews, GLM-5.4 at high effort for difficult reasoning or multimodal work, DeepSeek for mechanical tasks, and Kimi only when GLM-5.4 at high effort falls short on the hardest reasoning. These per-spawn choices override the baseline only for the matching task.

When `defaultModel` is set, `modelProfile: "economy"` is redundant because the persistent config layer wins unless the coordinator supplies a per-spawn model.
