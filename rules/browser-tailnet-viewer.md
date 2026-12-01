---
alwaysApply: false
applyTo: "container/browser-viewer/**, setup/browser-tailnet-viewer*, scripts/browser-viewer*, src/browser-viewer-native.test.ts, docker-compose.yml, scripts/deploy.sh, docs/BROWSER-VIEWER.md — when implementing, enrolling, operating or verifying the private Tailscale noVNC viewer"
---

# Browser Tailnet Viewer

Before acting on this rule, read the complete contract at `skills/host-contracts/references/rules/browser-tailnet-viewer.md` (relative to the installed NanoClaw Host package root unless already realized as a project path).

Keep the viewer off until the owner-device TCP 443-only policy is verified. Never enable Funnel or publish CDP. Stop the affected action if the full contract cannot be read.
