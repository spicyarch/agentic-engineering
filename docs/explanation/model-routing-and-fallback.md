# Model routing and fallback

Why this repo assigns models the way it does, and how failover behaves. The operational tables live in [`.opencode/agents/orchestrator.md`](../../.opencode/agents/orchestrator.md) and [`examples/squad-routing.md`](../../examples/squad-routing.md); this page is the reasoning. Config-file specifics live in the [Configuration reference](../reference/configuration.md).

## Why GLM-5.4 is the baseline

It has the same listed Go price, context limit, and output limit as GLM-5.3, a newer release, and adds image/PDF input. Chosen on price parity and input support — no side-by-side benchmark comparison has been run.

## The shared Go allowance

All paid Go models draw from one allowance across a 5-hour window (20% of the monthly allowance), a weekly meter (50%, resets Monday 00:00 UTC), and the monthly meter. The 5-hour and weekly figures are first-party dashboard observation, not vendor-documented numbers (as of 2026-12-19). Switching models never resets a full meter. Each model's published "monthly limit" only says how much list-price usage fills that shared meter, so cheaper models stretch the same allowance further: DeepSeek Flash is the stretch, Kimi K3.1 Pro burns it fastest.

## Escalation and automatic fallback are different mechanisms

Task-based model selection (routing) picks the *initial* model from the kind of work. It is instruction-driven: the coordinator follows the table, but nothing enforces it. Automatic fallback reacts *after* a failure: rate limits and transient upstream errors move the session down a fixed chain. Task-based model selection decides what a task deserves; fallback decides what is still available.

## Why this chain order

```text
Go DeepSeek → Go GLM-5.4 → OpenRouter GLM-5.3 Flash → OpenRouter DeepSeek Flash → full OpenRouter GLM-5.3 → stop
```

- Subscription first: Go usage is already paid for.
- GLM-5.3 Flash before DeepSeek Flash: lower listed output price, same model family as the baseline roles.
- Full retail GLM last: automatic, but reached only if both cheap tiers fail.
- `stop`, not `cycle`: an earlier draft cycled. Cycling would repeat, automatically, the paid-retry pattern that caused the ~$187/48h manual-failover incident ([blog 002](../blog/002-one-week-with-opencode-cost-optimized-routing.md)).
- GPT Sol, Opus, and Kimi are excluded from the chain: one global chain cannot be scoped per task, and dropping routine work onto frontier pricing on a transient error is the exact failure mode this chain prevents.

## What the fallback does not do

- It does not cap dollars. The OpenRouter key's spend cap and available balance are the real guardrails; a key cap is not a balance, and a monthly cap is not daily-spike protection.
- Headless `opencode run`: for the headless exception, see [Configuration reference](../reference/configuration.md).
- Sessions restore their original model on the next real prompt, so paid spillover is bounded to the failing turn and its automatic resumes.
- Squad has its own fallback layer using bare Copilot model IDs. Watch spawn acknowledgments for a `fallback` source — those IDs are not OpenCode provider-qualified IDs.
