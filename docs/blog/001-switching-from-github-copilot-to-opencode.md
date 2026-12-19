# 001 Switching from GitHub Copilot Pro+ with Copilot Fusion to an OpenCode Stack

*Created: 2026-12-14*

## Why I Switched
GitHub Copilot Pro+ ($40/mo) with Copilot Fusion has a great UX, but I kept hitting token limits on real engineering work. I wanted an alternative that kept the single-app, multi-agent workflow (research, plan, build, review) with:

* **High monthly token capacity** within a **$100–$200/mo** budget
* **One unified harness** (no copying context between apps)
* **Maximum privacy available where possible**
* **Cross-platform + mobile continuity** (Ubuntu, Windows, and Android)

## What I Ruled Out
* **Pure Pay-As-You-Go (OpenRouter only):** Flexible, but routing routine repo searches and boilerplate edits through metered frontier APIs burns through budgets too fast.
* **Multi-Harness Splits (mixing IDEs/CLIs):** Works on paper, causes constant app-switching fatigue.

## Final Stack: OpenCode 2 + Hybrid Billing
I standardized on **OpenCode 2** (Desktop GUI + CLI) backed by two providers:

1. **OpenCode Go Plus ($40/mo):** Flat-rate shared pool that absorbs high-volume coding, fast repo exploration, and parallel helper sub-agents.
2. **OpenRouter (Capped PAYG):** Reserved strictly for frontier planning, architecture, and critical reviews, with Zero Data Retention enabled.

## Multi-Agent Routing (initial setup, 2026-12-14 — superseded)

Current routing lives in [the README](../../README.md). This table is the original setup, kept for the story. Both the Desktop GUI and CLI share one global `opencode.json` config that maps each role to a specific model; the working copy is [`examples/opencode.json`](../../examples/opencode.json):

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
* **Ubuntu & Windows:** Identical behavior using the same global config.
* **Android (OpenCode Mobile):** Connects to the laptop's OpenCode 2 background service via QR-code pairing over **Tailscale** (free personal tier)—full session continuity on Wi-Fi or cellular with no open router ports.

## Ubuntu Setup Gotchas
* **Skip the AppCenter Snap for the GUI:** The Snap desktop component is tied to OpenCode 1. Install the official OpenCode 2 `.deb` from `opencode.ai/download` and use the v2 CLI installer.
* **Verify exact model slugs:** Unrecognized slugs in `opencode.json` don't throw a loud error—they silently fall back to your default model. Confirm provider slugs with `opencode models`.
* **Different shortcuts:** Plan/Build switching is `Ctrl + .` in the Desktop GUI (`Shift + Tab` is TUI-only).

Next: the [one-time setup in the README](../../README.md#one-time-global-setup), then [what the first week changed](002-one-week-with-opencode-cost-optimized-routing.md).