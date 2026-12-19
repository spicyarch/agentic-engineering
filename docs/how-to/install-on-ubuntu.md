# Install OpenCode 2 on Ubuntu

Install the OpenCode 2 desktop app and CLI on Ubuntu. Time: ~10 minutes.

Narrative for why this setup exists: [001 — Switching from GitHub Copilot Pro+ with Copilot Fusion to an OpenCode Stack](../blog/001-switching-from-github-copilot-to-opencode.md).

## Steps

1. **Download the official OpenCode 2 `.deb`** from `opencode.ai/download`.
   - Do **not** install the GUI from the Ubuntu AppCenter: the Snap desktop component is tied to OpenCode 1.
2. **Install the `.deb`:**

   ```sh
   sudo apt install ./<downloaded-file>.deb
   ```

3. **Install the CLI with the v2 CLI installer** from the same `opencode.ai/download` page.
4. **Launch the Desktop GUI** and confirm Plan/Build switching works with `Ctrl + .`.
   - `Shift + Tab` is TUI-only; it does not switch Plan/Build in the Desktop GUI.

## Before editing `opencode.json`

Run `opencode models` and confirm your provider slugs before editing `opencode.json`. Unrecognized model slugs fail silently — the config loads, but requests fall back to your default model with no error. The full slug-check walkthrough is in [Set up OpenCode globally](../how-to/set-up-opencode-globally.md).
