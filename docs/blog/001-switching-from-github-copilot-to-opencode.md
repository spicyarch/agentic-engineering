# 001 Switching from GitHub Copilot Pro+ with Copilot Fusion to an OpenCode Stack

*Created: 2026-12-14*

## Why I Switched
GitHub Copilot Pro+ ($40/mo) with Copilot Fusion has a great UX, but I kept hitting token limits on real engineering work. I wanted an alternative that kept the single-app, multi-agent workflow (research, plan, build, review) with:

* **High monthly token capacity** within a **$100–$200/mo** budget
* **One unified harness** (no copying context between apps)
* **Frontier work routed through providers covered by zero-data-retention agreements**
* **Cross-platform + mobile continuity** (Ubuntu, Windows, and Android)

## What I Ruled Out
* **Pure Pay-As-You-Go (OpenRouter only):** Flexible, but routing routine repo searches and boilerplate edits through metered frontier APIs burns through budgets too fast.
* **Multi-Harness Splits (mixing IDEs/CLIs):** Works on paper, causes constant app-switching fatigue.

## Final Stack: OpenCode 2 + Hybrid Billing (as of 2026-12-14)

> [2026-12-19: today's config also uses OpenRouter for automatic fallback tiers 3–5, not just frontier work — see [Model routing and fallback](../explanation/model-routing-and-fallback.md).]

I standardized on **OpenCode 2** (Desktop GUI + CLI) backed by two providers:

1. **OpenCode Go Plus ($40/mo):** Flat-rate shared pool that absorbs high-volume coding, fast repo exploration, and parallel helper sub-agents.
2. **OpenRouter (Capped PAYG):** Reserved strictly for frontier planning, architecture, and critical reviews, with Zero Data Retention enabled.

## Multi-Agent Routing (initial setup, 2026-12-14 — superseded)

Current routing lives in [the README](../../README.md). This table is the original setup, kept for the story. Both the Desktop GUI and CLI share one global `opencode.json` config that maps each role to a specific model; today's config is [`examples/opencode.json`](../../examples/opencode.json), and it differs from this table:

| Role | Model | Provider | Purpose |
| :--- | :--- | :--- | :--- |
| `title` | DeepSeek V4.1 Flash | OpenCode Go Plus | Session title generation (replaces the deprecated `small_model`) |
| `plan` | GPT Sol latest (`gpt-sol-latest`) | OpenRouter | Daily research and architecture |
| `build` | Kimi K3.1 Pro | OpenCode Go Plus | Primary implementation |
| `explore` | DeepSeek V4.1 Flash | OpenCode Go Plus | Fast grep and file reading |
| `general` | GLM-5.3 | OpenCode Go Plus | Parallel helper tasks |
| `@architect` | Claude Opus 5.5 | OpenRouter | On-demand sub-agent for deep design and PR review; editing tools limited to Markdown files |

## Privacy

Privacy is model-dependent, not a Go Plus-wide guarantee (as of 2026-12-14):

* **Gateway:** OpenCode says its gateway passes prompts through without storing them (hosted agents excepted), and its [Go privacy table](https://opencode.ai/docs/console/go/#privacy) listed my selected Go models with 0-day retention.
* **DeepSeek's ZDR agreement** was set to expire **2026-12-31** and required the **Global** region; training endpoints are blocked by default unless an admin enables them.
* **Not claimed:** abuse-monitoring retention is not published, so I do not claim "no prompt logging." Frontier tasks use OpenRouter with ZDR enabled.

[Full privacy research and sources](../research/001-opencode-go-plus-privacy.md)

## Cross-Platform & Android Continuity
Ubuntu, Windows, and Android all run off the same global config — the Android phone reaches the laptop's OpenCode 2 background service over Tailscale, and the pairing steps live in [Pair Android over Tailscale](../how-to/pair-android-over-tailscale.md).

## Ubuntu Setup Gotchas
Ubuntu setup had three gotchas — the AppCenter Snap, silent slug fallbacks, and different shortcuts. The working install steps live in [Install OpenCode 2 on Ubuntu](../how-to/install-on-ubuntu.md); the slug check is part of [Set up OpenCode globally](../how-to/set-up-opencode-globally.md).

Next: [install OpenCode 2 on Ubuntu](../how-to/install-on-ubuntu.md) or [pair Android over Tailscale](../how-to/pair-android-over-tailscale.md), then [what the first week changed](002-one-week-with-opencode-cost-optimized-routing.md).