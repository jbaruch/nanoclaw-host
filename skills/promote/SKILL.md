---
name: promote
description: Promote agent-created skills and rules from deployment staging to plugin GitHub repos — opens a PR from staging, then hands the review, merge, and publish-confirmation lifecycle to the release skill. Use when there are new items on staging, after check-staging shows pending items, or when asked to deploy skills, push to production, or publish rules to a plugin repo. The promote scripts keep the historical `TILE_NAME` env var.
---

# Promote from Staging

Process steps in order. Do not skip ahead.

Runs the plugin-repo PR lifecycle on content in the agent's deployment staging area. End state is a merged PR whose registry publish has been confirmed through the `coding-policy` release contract — not merely a merged PR. Same review discipline as source-code PRs: no direct pushes to `main`.

## Step 1 — Review what is pending

```bash
./scripts/check-staging.sh
```

On failure, report the sanitized diagnostic, ask the operator to check deployment access and stop. If staging is empty, finish here. Review each item before promoting. Proceed immediately to Step 2.

## Step 2 — Determine the target plugin

Each item belongs to exactly one plugin:

| Content | Target plugin | GitHub repo |
|---------|---------------|-------------|
| Admin/operational skills | `nanoclaw-admin` | jbaruch/nanoclaw-admin (private) |
| Trusted shared operational | `nanoclaw-trusted` | jbaruch/nanoclaw-trusted |
| Security rules for untrusted | `nanoclaw-untrusted` | jbaruch/nanoclaw-untrusted |
| Shared behavior (all containers) | `nanoclaw-core` | jbaruch/nanoclaw-core |
| Host agent conventions | `nanoclaw-host` | jbaruch/nanoclaw-host |

Proceed immediately to Step 3.

## Step 3 — Open the PR

`TILE_NAME` is the env var the scripts read. It keeps its historical spelling — do not substitute a `PLUGIN_NAME` variant, which the scripts do not recognise.

```bash
# Promote a specific skill to a plugin
TILE_NAME=nanoclaw-admin ./scripts/promote-from-host.sh heartbeat

# Promote all skills + rules for a plugin
TILE_NAME=nanoclaw-admin ./scripts/promote-from-host.sh all

# Promote only rules
TILE_NAME=nanoclaw-trusted ./scripts/promote-from-host.sh --rules-only
```

Inputs: `TILE_NAME` selects the plugin, the argument selects the scope (`all`, one skill by name, or `--rules-only`).

Output: `PR opened: <url>` and `Branch: <name>` on stdout — capture both. On nonzero exit or missing output, keep staging, report the sanitized diagnostic and ask the operator to check for an existing PR before retrying. Finish here on either error.

See `nanoclaw/scripts/promote-to-tile-repo.sh` for validation and branch naming. Opening the PR starts Codex policy and Claude quality review through the target repository's PR-event workflow.

Proceed immediately to Step 4.

## Step 4 — Ship through the release skill

```
Skill(skill: "release")
```

One typed call, and it runs to completion: it watches the PR to a terminal review state, carries the fix loop, merges, and confirms the registry publish. Do not treat its internals as steps of this skill and do not re-enter it partway — invoke it once and branch on what it returns.

Two things this skill owns that `release` cannot know:

**Fix in staging, not in the plugin clone.** When the review asks for a change, edit the deployment staging copy and push the fixup onto the same branch. A fix applied in the clone is regressed by the next re-promote of that skill.

```bash
TILE_NAME=<plugin> ./scripts/push-staged-to-branch.sh \
  <local-staging-dir> <plugin> <branch> "<commit msg>" <skill|all|--rules-only>
```

Inside containers, the equivalent is the `push_staged_to_branch` MCP tool. Both use `nanoclaw/scripts/push-staged-to-branch.sh`. The push updates the open PR; its `synchronize` event starts both reviewers.

**Never hand-roll the review watch.** `coding-policy: ci-safety` routes it through `skills/release/watch-pr-reviews.sh` alone — the gate fields it resolves, its poll interval, and its give-up budget live in that script's header.

Plugin repos run `publish.yml` on push to `main`. The release skill checks PR-time CI and both review verdicts before merging, then confirms the registry publication.

If `release` returns without publication confirmation, keep staging, report the blocker and ask the release owner to verify publication. Stop here. Otherwise proceed immediately to Step 5.

## Step 5 — Confirm installation

For the Host plugin, install the published ACR tag in the local consumer using the Host README. Use `tessl update` for a legacy Tessl consumer. For container plugins, use the supported host refresh or canonical deploy. Follow a queued refresh to completion. Check the installed version locally (host) or in the deployed orchestrator (container).

Unless the exact published version is confirmed, retain staging, report the blocker and ask the operator to check the installation log. Stop here. Otherwise proceed immediately to Step 6.

## Step 6 — Verify the installation context

For Host, compare local files and staging with the release. Keep staging for worker verification. Report the match or ask the release owner to investigate discrepancies. Finish here.

After refresh or canonical deploy, verify a new worker in the target chat and slot after installation. If spawn evidence is missing, keep staging, report the pending check and hand off to the release owner under `rules/no-deferral.md` for worker-safe refresh. Finish here on handoff. Resume Step 6 with spawn proof.

With spawn proof, proceed immediately to Step 7.

## Step 7 — Run verified staging cleanup

Invoke `Skill(skill: "verify-tiles")` on the verified worker, using the version that requires a complete staged and installed skill match before deletion. On failure or missing verification, keep drafts, ask the release owner to check the installed copy and finish here. Never use a manual delete as a fallback.

Rule drafts are outside that skill's cleanup contract. Keep them unless the authorized release verifier has a supported cleanup operation that checks the recorded evidence. Report the exact drafts retained. Finish here.

## Non-negotiables

- **Always `--repo`** in every `gh` call. Defaults leak to upstream.
- **Never push directly to `main`** on any plugin repo — always PR.
- **Never edit plugin repos directly** — all content flows through deployment staging → promote / push-staged pipeline.
- **Never report a plugin shipped** on a merge alone — only on the release contract's confirmation.
- **Never hand-roll a review watch or a publish watch** — `Skill(skill: "release")` owns both.
