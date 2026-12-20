---
name: check-staging
description: List agent-made changes on the deployment staging area that are not yet promoted to plugins, grouped as new skills, skill overrides and every staged file (rules and whole skill directories) by plugin. Use before running promote, or when the user asks what's on staging, what's unreleased or what's pending promotion.
---

# Check Staging

Process steps in order. Do not skip ahead.

## Step 1 — List pending changes

Run the private NanoClaw checkout’s `scripts/check-staging.sh` from that checkout root. The script is supplied by that checkout, not this skill package.

```bash
./scripts/check-staging.sh
```

### Output

Shows two sections:

**Skills** — from `groups/{group}/skills/`:
- `{name} (new)` — new skill, not yet in any plugin
- `{name} (override via tessl__{name})` — patch to an existing plugin skill

**Staged files** — every regular file under `groups/{group}/staging/{tile-name}/`:
- Listed by plugin subdirectory: rules (e.g., `nanoclaw-untrusted/internal-reasoning.md`) and each file of a staged skill directory (e.g., `nanoclaw-admin/skills/x/SKILL.md`, `.../scripts/run.sh`)
- The path segment is literally `{tile-name}` in staging even though the directory it holds is named for a plugin repo — it is a real path, not prose

Empty sections mean nothing pending for that type.

### Example Output

```
Skills:
  check-email (override via tessl__check-email)
  morning-brief (override via tessl__morning-brief)

Staged files:
  nanoclaw-untrusted/bad-actor-disengage.md
  nanoclaw-core/not-for-me-silence.md
```

Finish here.
