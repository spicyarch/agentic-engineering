# Agent instructions for this repo

## Agent skills

The workflow below comes from an installed skills package ([github.com/mattpocock/skills](https://github.com/mattpocock/skills)). In THIS repo it is barely installed: `.opencode/skills/` contains only `adhd-docs`, and there is no `.opencode/commands/` directory — none of the slash commands these docs reference (`/triage`, `/wayfinder`, `/grill-with-docs`, `/improve-codebase-architecture`) are available here. The sections below and `docs/agents/` keep the conventions those commands rely on for reference.

### Issue tracker

Issues are tracked in GitHub Issues for `spicyarch/agentic-engineering` using the `gh` CLI. See `docs/agents/issue-tracker.md`.

### Triage labels

The five canonical triage states use their default label strings. See `docs/agents/triage-labels.md`.

### Domain docs

Domain docs use a single-context layout. See `docs/agents/domain.md`.
