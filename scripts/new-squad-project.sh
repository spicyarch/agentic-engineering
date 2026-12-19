#!/usr/bin/env bash
# Bootstrap a new repository with Squad and this repo's cost-optimized routing.
#
# The team roster is intentionally NOT created here: open OpenCode in the new
# repository and describe the project. The Squad coordinator infers the scope
# and casts 3-5 specialists (names and roles) for that specific project.
#
# Usage: new-squad-project.sh <target-directory>
set -euo pipefail

usage() {
  echo "usage: $0 <target-directory>" >&2
  exit 1
}

[[ $# -eq 1 ]] || usage
TARGET="$1"
GOLDEN_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

command -v squad >/dev/null 2>&1 || { echo "error: squad CLI not on PATH" >&2; exit 1; }
command -v jq >/dev/null 2>&1 || { echo "error: jq not on PATH" >&2; exit 1; }

mkdir -p "$TARGET"
cd "$TARGET"

if [[ -e .squad ]]; then
  echo "error: $TARGET already contains .squad/; refusing to modify an existing team" >&2
  exit 1
fi

echo "==> squad init"
squad init --client opencode

echo "==> merging model baselines"
jq -s '.[0] * .[1]' .squad/config.json "$GOLDEN_ROOT/examples/squad-config.json" \
  > .squad/config.json.tmp && mv .squad/config.json.tmp .squad/config.json

if [[ -f .squad/routing.md ]] && ! grep -q "## Model Selection Per Spawn" .squad/routing.md; then
  echo "==> appending per-spawn routing rules"
  printf '\n' >> .squad/routing.md
  cat "$GOLDEN_ROOT/examples/squad-routing.md" >> .squad/routing.md
fi

echo "==> squad doctor"
squad doctor

echo
echo "Done. Model baselines and routing rules are in place."
echo "Next: open OpenCode in this directory, start a session, and describe the"
echo "project scope. The Squad coordinator will propose and cast the team from"
echo "that scope. Scribe is pre-routed to DeepSeek; add overrides for any cast"
echo "member that needs one."
