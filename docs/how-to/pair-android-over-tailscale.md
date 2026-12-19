# Pair Android over Tailscale

Connect OpenCode Mobile on Android to the laptop's OpenCode 2 background service via QR-code pairing over Tailscale. Time: ~15 minutes (Tailscale on two devices plus pairing).

Narrative for why this setup exists: [001 — Switching from GitHub Copilot Pro+ with Copilot Fusion to an OpenCode Stack](../blog/001-switching-from-github-copilot-to-opencode.md).

## Steps

1. **Install Tailscale on the laptop and the Android phone.** The free personal tier is enough.
2. **Sign both devices into the same Tailscale network.**
3. **On the laptop, start the OpenCode 2 background service** and leave it running:

   ```sh
   opencode service start
   ```

   `opencode service start` explicitly starts the shared background service that owns sessions and pairing (OpenCode normally starts it automatically; pairing requires it).
4. **On Android, open OpenCode Mobile and pair by scanning the pairing QR code** for the laptop's OpenCode 2 background service.
5. **Verify:** open a session from the phone and confirm it continues the laptop's session.

## What this gets you

- Full session continuity over Wi-Fi **or** cellular.
- No open router ports: traffic rides the Tailscale network.
