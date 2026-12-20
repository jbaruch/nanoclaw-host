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

**Staged files** — every regular file under `groups/{group}/staging/`, one directory per plugin (`staging/<plugin>/`):
- Rules under `<plugin>/rules/` (e.g., `nanoclaw-untrusted/rules/internal-reasoning.md`) and each file of a staged skill directory under `<plugin>/skills/` (e.g., `nanoclaw-admin/skills/x/SKILL.md`, `nanoclaw-admin/skills/x/scripts/run.sh`)
- Promotion ships only `rules/*` and `skills/*`; a file elsewhere is listed but not promoted

Empty sections mean nothing pending for that type.

### Example Output

```
Skills:
  check-email (override via tessl__check-email)
  morning-brief (override via tessl__morning-brief)

Staged files:
  nanoclaw-untrusted/rules/bad-actor-disengage.md
  nanoclaw-core/rules/not-for-me-silence.md
```

Finish here.
