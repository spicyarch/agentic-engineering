# 002 One Week with OpenCode: Cost-Optimized Routing

*Created: 2026-12-19*

Last week I moved my coding setup to OpenCode. This week I found out where the money goes.

## What worked

One harness for desktop and CLI, parallel agents, and a mix of a flat Go plan with pay-as-you-go OpenRouter. That carried real project work, including an Azure deployment. The setup from [the first post](001-switching-from-github-copilot-to-opencode.md) held up.

## What I got wrong

I spent about $187 in 48 hours during manual failover. That was the wake-up call.

Three things caused it:

- Paid Go models share one allowance across 5-hour, weekly, and monthly windows. Switching models does not reset it.
- Agent pins kept sending work to the old model after I changed the session model.
- My first defaults were not right. The orchestrator had its own pin, separate from the global config.

## What I changed

Routine coding, review, and coordination run on GLM-5.4. Exploration and mechanical work run on DeepSeek. GPT Sol handles architecture proposals, and Opus handles critical reviews. Hard reasoning and multimodal work use GLM-5.4 at high effort, with Kimi in reserve for the rare task where that is not enough. The coordinator picks these by task, so I do not have to remember them.

When a model hits its limit, the fallback runs in this order: Go DeepSeek, Go GLM-5.4, OpenRouter GLM-5.3 Flash, OpenRouter DeepSeek Flash, then full OpenRouter GLM-5.3. Then it stops. It does not loop back through the list. The global config is in [the examples](../../examples/opencode.json).

Squad uses GLM for normal engineering and review, and DeepSeek for the scribe role. That keeps routine work on the subscription before any paid fallback. Design and critical review escalate per task.

## Starting a new project

Clone this repo once, then from the new project:

```bash
~/code/spicyarch/agentic-engineering/scripts/new-squad-project.sh .
```

That initializes Squad, merges the model baselines, and appends the per-spawn routing rules. Then open OpenCode and describe the project in one or two sentences — the coordinator proposes and casts the team from that scope, so names and roles fit the project instead of being copied from somewhere else. After that you just work; routing and fallback are already handled.

