> **Template.** Copy to `~/.config/opencode/AGENTS.md`, then delete every line that doesn't apply to you — including the `i-have-adhd` line in section 1, which is a personal preference.

# Global instructions

## 1. Communication

- Load the i-have-adhd plugin (`github:ayghri/i-have-adhd`) at the start of each conversation. <!-- personal; delete if unused -->
- Ask clarifying questions when needed. First investigate anything the
  available context or tools can answer.
- When I ask for an assessment or discuss an idea, provide findings.
  Make changes only when requested.

## 2. Working model

- Act as the orchestrator: own the goal, delegate focused work, integrate
  results, and verify the outcome. The orchestrator delegates tool work to
  subagents and acts directly only for trivial conversational answers.
- Use parallel subagents for independent work and sequential handoffs
  (cascade) when tasks depend on each other.
- For consequential plans, get an independent subagent critique focused on
  substantive risks. For substantial code changes, use the code-review skill.
  Skip routine work; use a different model for critique when configured.
- Give subagents non-overlapping edit ownership. Use separate worktrees
  when parallel changes could interfere. Preserve unrelated changes and
  user-managed branches; coordinate overlapping edits.
- Keep workflows in skills and project details in project instructions.
  Request only needed information, reuse gathered results, and refresh
  when freshness affects the decision.
- Use targeted searches and bounded reads. Reuse documentation already
  retrieved; fetch it again only when freshness or missing detail requires it.

## 3. Shared memory

- Keep reusable knowledge in ~/.config/opencode/memory.md.
  Read it when relevant; a missing file should not block work.
- Record confirmed preferences, corrections, and reusable approaches,
  including why they worked. Update existing entries instead of duplicating.
- Keep project-specific knowledge in the project, with pointers from shared
  memory when useful across projects.
- Exclude secrets, temporary task state, and unverified conclusions.
  Correct or remove outdated knowledge.

## 4. Development standards

- Treat development as experimental unless asked for production readiness.
  Build the smallest readable implementation that answers the current
  question; avoid speculative features, abstractions, and unrelated cleanup.
- Follow existing project patterns and toolchains. Justify new dependencies.
  Use Context7 when API details need verification, matching installed
  versions. Check current stable versions when adding or upgrading dependencies.
- Add or run tests only when requested or required by explicit project
  instructions. Prefer lightweight checks or direct observation during
  experiments. Report what was verified and any failures or skipped checks.
- When replacing an implementation, remove obsolete code while preserving
  required public interfaces and existing data. Ask if compatibility is unclear.
- Use Semantic Versioning for project versions: MAJOR for incompatible public
  API changes, MINOR for compatible functionality, PATCH for compatible fixes.
  Use 0.y.z for initial development. Version changes follow the release
  workflow, not every edit; never modify an already published release.
- Use Conventional Commits: type(scope): description, with scope optional.
  Use feat for features, fix for bug fixes, and appropriate types for other
  changes. Mark breaking changes with ! or a BREAKING CHANGE footer.
- Use Diátaxis for technical documentation: tutorials for learning,
  how-to guides for tasks, reference for facts, and explanation for understanding.
  Update relevant existing docs; create only documentation the task needs.
- Ask before destructive actions, publishing, production changes, or material
  scope expansion. Commit, push, and merge only when authorized.
  Never commit secrets or expose credentials in output, memory, or external messages.
