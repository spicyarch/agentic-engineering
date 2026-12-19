# Rate-limit fallback configuration

The deployable source of truth is [`rate-limit-fallback.json`](rate-limit-fallback.json). Copy it to `~/.config/opencode/rate-limit-fallback.json` and enable the pinned V2 plugin from [`opencode.json`](opencode.json).

The finite chain is Go DeepSeek → Go GLM-5.4 → OpenRouter GLM-5.3 Flash → OpenRouter DeepSeek Flash → full OpenRouter GLM-5.3. It uses subscription allowance before paid models, tries lower-output-cost GLM Flash first, includes full retail GLM automatically, and stops after exhaustion instead of cycling.

Task selection is separate: the orchestrator and Squad routing guidance choose the initial model from the work. Fallback only reacts to rate limits and transient provider failures; it does not decide that a task needs a stronger model.

The plugin is not a spending cap. Keep a hard cap on the dedicated OpenRouter key and verify available credits. Headless `opencode run` does not use model-switching fallback by default. The V2 entry point reads this file at setup, so use `/reload` after editing it.

See the [plugin documentation](https://github.com/azumag/opencode-rate-limit-fallback) for ordered-chain, session-restoration, subagent, and headless behavior.
