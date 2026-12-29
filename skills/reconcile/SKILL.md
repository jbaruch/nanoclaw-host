---
name: reconcile
description: Verify that all tessl plugins are in sync between git source, tessl registry, and the deployed orchestrator. Reports drift, unpublished content, untracked files, and version mismatches. Use when plugin state seems wrong, container behavior looks stale, you suspect out-of-sync plugins, or need to check plugin health before a release. Run after promoting skills or after any manual plugin edits. The script keeps its historical name, `./scripts/reconcile-tiles.sh`.
---

# Reconcile Plugins

Process steps in order. Do not skip ahead.

Full reconciliation check across all three plugin locations: git source, the tessl registry, and the deployed orchestrator.

## Step 1 — Run the reconcile script

```bash
./scripts/reconcile-tiles.sh
```

The filename keeps the historical `tiles` spelling — it is the real script name, not prose. There is no `reconcile-plugins.sh`.

It checks three things:

1. **Registry vs git** — diffs every rule and skill file between the registry-installed plugins and the git source baked into the orchestrator image
2. **Untracked files** — stale files on the deployment host that aren't in git (leftover from manual copies)
3. **Version alignment** — compare the repo manifest with the orchestrator’s installed version. Use the registry version printed alongside them when available

On exit `0`, report any pending publication and finish. If the script aborts, report the diagnostic and stop. Otherwise proceed immediately to Step 2 on exit `1`.

## Step 2 — Apply the fix for each reported issue

| Label | Meaning | Fix |
|-------|---------|-----|
| DRIFT | Registry and git have different content | Publish the plugin to push git changes into the registry |
| GIT-ONLY | File in git but not in registry | Publish the plugin to register the missing file |
| REGISTRY-ONLY | File in registry but not in git | Remove only confirmed orphans. Otherwise retain the file and report it as unresolved |
| MISMATCH | Repo and installed versions differ | Publish if the repo leads both versions. Reinstall if the registry matches the repo and installation lags. Report other cases as unresolved |
| Untracked | Files on the deployment host not in git | Delete the untracked files from the deployment host |

Any fix whose remedy is "publish the plugin" goes through `Skill(skill: "release")`, never a direct push — see `rules/tile-content-pipeline.md`.

If a lookup fails, report the diagnostic and leave the affected plugin untouched. Report failed fixes and unexplained results as unresolved. If no fix succeeded, stop. Otherwise proceed immediately to Step 3.

## Step 3 — Re-run until clean

```bash
./scripts/reconcile-tiles.sh
```

Report recurring issues as blocked and skip them on subsequent passes. If only blockers remain, stop. Otherwise apply Step 1’s exit rules.

## When to run

- After every promote cycle
- After manual plugin edits
- When container behavior seems stale or wrong
- Before creating a release or snapshot
