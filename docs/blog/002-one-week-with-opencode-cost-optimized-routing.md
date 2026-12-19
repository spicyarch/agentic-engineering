# 002 One Week with OpenCode: Cost-Optimized Routing

*Created: 2026-12-19*

Last week I moved my coding setup to OpenCode. This week I found out where the money goes.

## What worked

One harness for desktop and CLI, parallel agents, and a mix of a flat Go plan with pay-as-you-go OpenRouter. That carried real project work, including an Azure deployment. The setup from [the first post](001-switching-from-github-copilot-to-opencode.md) held up.

## What I got wrong

I spent about $187 in 48 hours on OpenRouter. The sequence: the Go allowance ran out mid-run, I switched models by hand to retail OpenRouter models to keep going, and agent pins kept routing work to models I thought I had moved off — so the metered bill kept climbing while I believed I was on the flat plan. Switching models never reset anything, because all paid Go models share one allowance. No hard cap, no automatic fallback: the automatic part I fixed with a stop-ordered chain; the cap is a dashboard setting I now check before long runs.

## What I changed

- Task-based model selection: one task-to-model table, applied by the orchestrator, so the model is picked from the work instead of remembered.
- Matching pins everywhere, so no agent drifts back to an old model.
- A terminating automatic fallback chain, replacing manual switching: a rate limit now steps the session down a fixed chain and stops, instead of me hand-picking paid models to keep a run alive.

The full routing table is in [`examples/squad-routing.md`](../../examples/squad-routing.md); the fallback order, and why it stops instead of cycling, is in [Model routing and fallback](../explanation/model-routing-and-fallback.md#why-this-chain-order).

## Squad

I also started using [Squad](https://github.com/github/squad), a multi-agent runtime that lives in each repository: a coordinator casts specialist Squad agents from the project's scope (a cast is Squad's own term for its agent roster) and routes work to them. Routine engineering and review default to GLM, the scribe — the agent that merges recorded decisions — runs on DeepSeek, and design or critical review escalates per task.

Next checkpoint: the first real rate-limit fallback, and whether the chain behaves as configured. That goes in 003.
