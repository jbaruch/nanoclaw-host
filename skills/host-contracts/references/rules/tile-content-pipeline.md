---
alwaysApply: true
---

# Tile Content Pipeline

Plugin content updates flow through staging and promotion. Both promotion and local feature PRs require the Codex policy review, Claude quality review, passing CI and lint, and a version bump for publication. Publish container plugins through the coding-policy ACR publishing gate. Follow the registry transition in `skills/host-contracts/references/rules/host-conventions.md` and the publication checks in `skills/host-contracts/references/post-merge-publish-watch.md`.

## Direct edits from the runtime are forbidden

Never push content directly to a plugin repo for a "quick fix" from the NAS, the deployment host or the running orchestrator's filesystem. Direct pushes bypass review and risk version conflicts with smart-publish.

## The staging path

1. Push the content to deployment staging: `staging/{tileName}/rules/{name}.md` or `staging/{tileName}/skills/{name}/SKILL.md`
2. Promote with `TILE_NAME={tileName} ./scripts/promote-from-host.sh`

## Feature-branch PRs are OK

Branch + PR work on a plugin repo (e.g., `jbaruch/nanoclaw-admin`) from a local clone is fine. That route flows through the plugin's PR-time reviewer workflows + the post-merge publish pipeline, which is the same review surface the staging→promote path uses.
