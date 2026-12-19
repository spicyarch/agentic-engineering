# GitHub Squad model configuration

The deployable source of truth is [`squad-config.json`](squad-config.json). The bootstrap script ([`../scripts/new-squad-project.sh`](../scripts/new-squad-project.sh)) merges it into each new repository's `.squad/config.json` automatically.

The example deliberately keeps routing small:

- `defaultModel` puts normal engineering and review roles on Go GLM-5.4.
- `scribe` starts on Go DeepSeek. Scribe is a Squad built-in, so this override applies in every repository.

There is no fixed team snapshot to import. Team casting is scope-driven: the coordinator proposes and casts 3-5 specialists from the project's description, so names and roles differ per project. After casting, add `agentModelOverrides` entries keyed by the actual lowercase cast names when a member needs a different model (for example a dedicated `architect` on Opus). Do not add overrides for names that do not exist in the roster.

Override keys are cast names, not job titles. Do not add generic `lead`, `backend`, `frontend`, or `tester` entries to a repository whose cast uses different names.

The config supplies baselines, not task-aware selection. The bootstrap script appends [`squad-routing.md`](squad-routing.md) to each repository's `.squad/routing.md`, directing the coordinator to use GPT Sol for architecture proposals, Opus for critical reviews, GLM-5.4 at high effort for difficult reasoning or multimodal work, DeepSeek for mechanical tasks, and Kimi only when GLM-5.4 at high effort falls short on the hardest reasoning. These per-spawn choices override the baseline only for the matching task.

When `defaultModel` is set, `modelProfile: "economy"` is redundant because the persistent config layer wins unless the coordinator supplies a per-spawn model.
