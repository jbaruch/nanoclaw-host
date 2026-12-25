# jbaruch/nanoclaw-host

Skills and rules for the NanoClaw host agent (Claude Code on Mac). Plugin promotion, container management, staging checks, repo-chain enforcement.

## Installation

For a Claude Code project on the Host that uses ACR, set `HOST_RELEASE_TAG` to
the exact tag of an already-published immutable GitHub release of NanoClaw Host
and run this from the consumer project directory.

```sh
acr install "github:jbaruch/nanoclaw-host@${HOST_RELEASE_TAG}" --agent claude-code --non-interactive
```

The [staging and promotion workflow](skills/promote/SKILL.md) still uses the
legacy Tessl publication and verification path. Use the Tessl install below
only when ACR is unavailable. Move Host-side consumers to ACR when their
project supports it.

```sh
tessl install jbaruch/nanoclaw-host
```

Installing the Host package with ACR does not deploy or activate anything on
the Mini. Mini runtime activation is a separate step.

In an ACR Claude Code installation, read Host rules in the generated project
instructions. A skill's relative link back to `rules/` is a source and Tessl
link. ACR does not install a separate `rules/` tree for Claude Code.

## Host publication

For a Host release, set the same unused version in `agent-plugin.yaml`,
`.tessl-plugin/plugin.json`, and the changelog. Tessl publishes that version
as-is. The ACR job publishes the exact pushed commit only when that push
increases the ACR manifest version. Neither publication job waits for the other.

To retry a transient ACR failure, rerun only the failed ACR job for the same
commit. If its tag already names another commit, leave it intact and prepare a
new version. Do not republish Tessl to retry ACR.

Confirm GitHub release immutability is enabled before the first release. After
publication, verify both channels and realize the exact GitHub tag in a clean
Host-side consumer before moving any consumer configuration. The shared fleet
policy reviewer can inspect ACR authoring metadata, but still materializes
dependency rules through Tessl. Using the exact ACR release as reviewer
authority requires a separate coding-policy change. Neither that change nor any
NanoClaw runtime or neighboring plugin migration is part of Host publication.

## Rules

Some rule entry points point to the full contract under
`skills/host-contracts/references/rules/`. Read the linked contract before
acting. Both packages ship the same contract files. With ACR and Tessl on
`PATH`, run `python3 tests/check-host-rule-delivery.py` to verify the installed
references and on-demand `nuke` skill in both packages.

| Rule | Summary |
|------|---------|
| [sessionize-rendered-capture](rules/sessionize-rendered-capture.md) | Fixed no-argument, read-only My Events capture through the validated existing private browser; installed-provider lookup and bounded output contract. |
| [meeting-chat-context](rules/meeting-chat-context.md) | Actual-main registered-chat evidence, current native member identity, complete bounded context and installed-provider rollout. |
| [agent-container-filter](rules/agent-container-filter.md) | Operating constraints for agent-container enumeration. The runtime owns the filter's output contract and regression tests. |
| [usage-log-reader](rules/usage-log-reader.md) | Runtime usage log owner, read-only consumers, and 90-day expiration |
| [social-chat-table-reader](rules/social-chat-table-reader.md) | Read-only contract for the admin social skill's `messages` and `registered_groups` reads: owner, required columns, Main and owner checks, no initialize/migrate, missing data is actionable unavailable, never approval |
| [scheduled-task-gate](rules/scheduled-task-gate.md) | Explicit model and applicable schedule on every scheduled task. Require a precheck when a cheap, reliable signal can skip a meaningful share of runs without losing coverage, subject to Coding Policy. |
| [agent-file-permissions](rules/agent-file-permissions.md) | Agent identity, private modes, descriptor-safe privileged repairs, atomic replacement, recovery archives and verification as the agent. |
| [whatsapp-channel-control](rules/whatsapp-channel-control.md) | Fixed-account owner-only channel relinking, private codes, saved-registration confirmation and the bounded live-phone testing authority. |
| [browser-precheck-evidence](rules/browser-precheck-evidence.md) | Versioned, bounded, read-only correlation of NanoClaw browser prechecks with Chrome recovery. |
| [browser-profile-storage](rules/browser-profile-storage.md) | Main-only private CDP, scheduled Main reads of approved notification links through the Host page tool, local Chrome profile excluded from all backups and Git, native Screen Sharing handoff, and the browser CI gate for each architecture. |
| [browser-tailnet-viewer](rules/browser-tailnet-viewer.md) | First-party private noVNC node enrollment, dedicated native state, owner-device TCP443-only policy and finite real-device validation. |
| [boyscout-host](rules/boyscout-host.md) | Host agent owns the full stack (source, plugin repos, scripts, deploy, NAS, containers) — fix any problem you find, except owner's-domain content (SOUL.md, personal skills, group memory). |
| [cross-tier-skill-state](rules/cross-tier-skill-state.md) | Cross-trust-tier skills must persist state under `/workspace/state/<skill-name>/` (RW in every container). Tier-pinned skills may use `/workspace/group/`. |
| [dual-agent-coexistence](rules/dual-agent-coexistence.md) | Two agents (AyeAye and host) update this system asynchronously. Never assume the latest version; never assume the other agent's work is stale or inferior without reading it. |
| [host-conventions](rules/host-conventions.md) | Deploy the orchestrator through `./scripts/deploy.sh` using the verified consumer’s `scripts/common.sh` interface. After cutover, NanoClaw runs only on the Mini. Its VM runbook covers read-only Compose preflight, relay-only recreation and two distinct rollbacks. |
| [flight-assist-location](rules/flight-assist-location.md) | Host-owned per-group location schema, owner-only atomic writes, non-owner readers and fresh location use. |
| [group-ipc-snapshots](rules/group-ipc-snapshots.md) | Protected v3 task projections, temporary legacy/v2 compatibility, native floating declarations, exact dispatch/binding proof and ordered reader retirement. |
| [page-intent](rules/page-intent.md) | Skills, contracts and code that drive or read web pages express intent, not exact page text; safety boundaries stay binding with stop-and-report; structural handles fail loudly |
| [no-deferral](rules/no-deferral.md) | Every session is the only session — fix problems now, not "later". Forbidden-pattern bullets enumerated. |
| [no-error-suppression](rules/no-error-suppression.md) | Never use `\|\| true`, `2>/dev/null`, empty `catch {}`, or any form of silent error swallowing in scripts. If something fails, it must fail visibly. |
| [orchestrator-dep-refresh](rules/orchestrator-dep-refresh.md) | When an npm-from-GitHub dep in `Dockerfile.orchestrator` ships a new version, the default `./scripts/deploy.sh` does NOT pick it up because BuildKit caches `RUN npm install -g <GitHub-repo>` by Dockerfile string, not by GitHub state. Use `./scripts/deploy.sh --no-cache` and verify the resulting dep version against the running container. |
| [overlay-tile-authoring](rules/overlay-tile-authoring.md) | Authoring contract for per-chat overlay tiles under `containerConfig.additionalTiles`: cadence frontmatter mandatory, one cadence per SKILL.md, reader-without-writer is a release blocker, live-runtime verification before shipped, cross-skill subprocess composition. |
| [persona-persist-reviewed](rules/persona-persist-reviewed.md) | Owner-approved persona proposals through reviewed PRs, with exact-byte verification before recording an applied decision. |
| [post-merge-publish-watch](rules/post-merge-publish-watch.md) | Every plugin-repo merge runs the `coding-policy: ci-safety` release contract through `skills/release` Step 7, never a hand-rolled watch. This plugin's specialization: pass the workflow FILE (`publish.yml`) as `resolve-publish-run.sh`'s `<workflow>` argument, never a display name. A run that can't be resolved is unresolved, never clean. |
| [repo-chain](rules/repo-chain.md) | Pull upstream updates directly into private NanoClaw; require explicit GitHub targets and authorization for upstream contributions. |
| [staging-diff-protocol](rules/staging-diff-protocol.md) | Before judging staging content: diff, read, reason, merge improvements, then decide. Stale = empty diff only. |
| [tessl-version-floating](rules/tessl-version-floating.md) | Authority-of-record for the Runtime-Managed Manifest Carve-Out (approved exception to `coding-policy: dependency-management`). Every covered `tessl.json` declares `"mode": "managed"` and floats `jbaruch/*` at `latest`; third-party pins, except in `jbaruch/nanoclaw`'s two unattended-update manifests where everything floats. Enforcement: `jbaruch/nanoclaw`'s `scripts/checks/tessl_manifests.py` (run in CI) for that pair, `coding-policy`'s `check-tessl-latest.sh` `SessionStart` hook for the nine plugin repos. |
| [snitchmd-image-floating](rules/snitchmd-image-floating.md) | Reviewed immutable Snitchmd image default, normal pin review and renewal, and unchanged operator override. |
| [sync-cli-floating](rules/sync-cli-floating.md) | The agent image's `reclaim-tripit-timezones-sync` install MUST stay specifier-less (approved exception to `coding-policy: dependency-management`, First-Party Co-Shipped Dependency Carve-Out). CI (`jbaruch/nanoclaw` `scripts/checks/sync_cli_floating.py`) verifies the bare reference AND the `ADD` refetch trigger directly above it. |
| [outbound-delivery-receipts](rules/outbound-delivery-receipts.md) | Native send-result bookkeeping, retired receipt tracking and the remaining shared protected capacity contract. |
| [memory-budget-policy](rules/memory-budget-policy.md) | Fixed immutable host/image memory analyzer and canonical metadata schema. On an explicit main-group request or the owner-approved weekly cadence, the main agent diets its group MEMORY.md and auto-memory index itself, moving text verbatim into linked files and never touching exempt active-rule sections. |
| [tessie-host-authority](rules/tessie-host-authority.md) | Protected native vehicle/chat authorization, dynamic non-archived selection, guarded empty-disabled opaque mounts, existing OneCLI gateway injection durable acceptance without automatic replay, and event-bound running-late delegation with a shared two-message limit. |
| [os-package-floating](rules/os-package-floating.md) | Bounded apt inventories, pinned bases and fail-closed CI checks. The reviewed Mini cutover retires only the dedicated Chromium Dockerfile after the versioned Host authority is published and installed. |
| [run-ledger-contract](rules/run-ledger-contract.md) | Authority-of-record for the host's `task_occurrences` run ledger: owner, record fields, `schema_version`, admin readers and their fallback, and the cross-pipeline rollout. |
| [task-restart-recovery](rules/task-restart-recovery.md) | Versioned interrupted-attempt intervals, email-claim recovery, morning-brief lock recovery and compatible reader rollout. |
| [tile-content-pipeline](rules/tile-content-pipeline.md) | Plugin content updates flow through staging → promote (forbids direct edits from the runtime). Feature-branch PRs against a plugin repo are OK — same review surface. |
| [ugos-compose-projects](rules/ugos-compose-projects.md) | Verify the approved consumer, exact revision and NAS runtime authority before creating symlinks, registering or starting a legacy project or storage or archive sidecar. Keep the Mini orchestrator and its rollback copy stopped on the NAS. |

## Skills

| Skill | Description |
|-------|-------------|
| [host-contracts](skills/host-contracts/SKILL.md) | Binding task-specific host procedures; each compact rule requires its full reference before the affected action. |
| [add-ugos-project](skills/add-ugos-project/SKILL.md) | Register a new Docker Compose project on UGOS Pro (NASync) when the compose file lives in the nanoclaw repo. Plumbs the `/volume1/docker/PROJECT_NAME` directory symlink, the in-repo `.env` symlink, and the UGOS Pro SQLite registration row so the project appears in the Projects UI without UGOS rewriting the tracked compose file. Use when adding a new sidecar that needs UGOS Pro UI Start/Stop visibility, when wiring a repo-tracked compose project onto the NASync for the first time, when migrating an existing service to the symlinked-compose topology, or when asked to "register a UGOS project" / "add a sidecar to UGOS Pro". |
| [check-staging](skills/check-staging/SKILL.md) | List pending skills and rules on the deployment staging area. Shows what the agent has created or updated that hasn't been promoted to plugins yet. Use before running promote, or when the user asks what's on staging. |
| [extract-to-overlay](skills/extract-to-overlay/SKILL.md) | Sequential workflow for migrating an admin-plugin skill, rule, or script set into a per-chat overlay plugin. Audits cadence frontmatter, state-plane couplings, and cross-skill imports; moves files across two plugin repos; updates per-group additionalTiles config; ships each side through the publish pipeline; verifies live materialisation. Use when extracting an admin skill to an overlay, refactoring admin content into per-chat plugins, splitting capabilities out of nanoclaw-admin, or wiring additionalTiles for a freshly extracted overlay. |
| [nuke](skills/nuke/SKILL.md) | Stop a registered group's running agent containers on the deployment host by Telegram group JID. The orchestrator starts a fresh container on the next message. Preserves registration, group files, and checkpoints. |
| [onecli-web](skills/onecli-web/SKILL.md) | Open the Mac mini's OneCLI dashboard for the owner and close it afterwards. OneCLI runs in the Mini's Lima VM and publishes its web (10254) and the API its login calls (10256) inside the VM only, so http://localhost:10254 opens neither on the laptop nor on the Mini, and with the web port alone the sign-in fails with "Failed to fetch". Use before asking the owner to sign in to OneCLI or to do anything in its web UI, such as importing a key or a service-account JSON, connecting an app, attaching a connection or a secret to an agent, or approving a request. |
| [promote](skills/promote/SKILL.md) | Promote agent-created skills and rules from deployment staging to plugin GitHub repos — opens a PR from staging, then hands the review, merge, and publish-confirmation lifecycle to the release skill. Use when there are new items on staging, after check-staging shows pending items, or when asked to deploy skills, push to production, or publish rules to a plugin repo. The promote scripts keep the historical `TILE_NAME` env var. |
| [reconcile](skills/reconcile/SKILL.md) | Verify that all tessl plugins are in sync between git source, tessl registry, and the deployed orchestrator. Reports drift, unpublished content, untracked files, and version mismatches. Use when plugin state seems wrong, container behavior looks stale, you suspect out-of-sync plugins, or need to check plugin health before a release. Run after promoting skills or after any manual plugin edits. The script keeps its historical name, `./scripts/reconcile-tiles.sh`. |
| [ship-code](skills/ship-code/SKILL.md) | Ship a committed code change to private NanoClaw (jbaruch/nanoclaw) through a reviewed PR, merge, and branch cleanup. Use when asked to ship a NanoClaw fix, open its PR, or merge its changes. Plugin repositories use the release skill directly. |
| [update-from-upstream](skills/update-from-upstream/SKILL.md) | Pull updates from qwibitai/nanoclaw directly into private NanoClaw through a reviewed PR, then deploy from the verified runtime checkout. Use when upstream has new features, when the user asks to update NanoClaw, or when /update-nanoclaw is invoked. |

See [CHANGELOG.md](CHANGELOG.md) for version history.

## Development dependencies

`agents.yaml` declares this repo's dev-time agent dependencies through ACR; `tessl.json` keeps only what ACR cannot carry yet. In a fresh checkout run `acr install` and `acr realize`, then `tessl install`. `AGENTS.md`, `CLAUDE.md` and the agents' skill and hook directories are generated and gitignored. See [tessl-version-floating](rules/tessl-version-floating.md) for the carve-out both manifests sit under.

- `jbaruch/coding-policy` comes from `agents.yaml` at `latest` (Runtime-Managed Manifest Carve-Out, `jbaruch/coding-policy: dependency-management`). Its `SessionStart` hook runs both deterministic checks: `check-acr-latest.sh` for `agents.yaml` and `check-tessl-latest.sh` for `tessl.json`. Removing the dependency leaves both manifests unchecked.
- `finsi/codex-review` stays in `tessl.json`, third-party and pinned. ACR v1 cannot represent its package-root skill (`acr migrate tessl`: `root_skill_requires_manual_migration`). Renewal mechanism: `tessl update --yes` runs each session via that hook and rewrites the pin once the registry passes it. Review the resulting manifest diff and land it as its own commit.

Read-only vehicle morning-summary evidence is specified by
`skills/host-contracts/references/tessie-morning-brief.md`; source authority is not
native deployment, complete firmware-alert coverage or vehicle-effect approval.

## Sessionize capture development

The capture runtime uses only Node standard libraries. Its scoped verification
uses `npm ci`, `npm run format:check`, `npm run typecheck` and `npm test`. The
formatter touches only the newly introduced capture/tooling files; existing prose
is outside this adoption. [Renovate](renovate.json) is this repo's only dependency
scanner. Its native [npm](https://docs.renovatebot.com/modules/manager/npm/) and
[GitHub Actions](https://docs.renovatebot.com/modules/manager/github-actions/)
managers cover the development tools and workflow pins. Updates run before 6am
on Mondays with `chore(deps)` commits and at most five concurrent PRs. Minor,
patch and digest updates [share one PR](https://docs.renovatebot.com/configuration-options/#groupname),
as required by [the owner's Renovate policy](https://github.com/jbaruch/nanoclaw/issues/1433).
