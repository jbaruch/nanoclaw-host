# Changelog

## 0.6.119 — 2027-01-01

- Allow the owner-approved host state dump to include WhatsApp credentials, and record both as exceptions to the vault rule.

## 0.6.118 — 2027-01-01

- Describe the nuke skill as restarting a container.

## 0.6.117 — 2027-01-01

- Shorten the nuke skill and state how to read and report its result.

## 0.6.116 — 2027-01-01

- Document the skill declaration that limits scheduled work to registered Main.

## 0.6.115 — 2026-12-30

- Update the publishing tools to their current reviewed versions.

## 0.6.114 — 2026-12-30

- Clarify the authorization check for NAS registration and remove repeated reconcile triggers.

## 0.6.113 — 2026-12-30

- ci(publish): gate publication on ACR skill lint

## 0.6.112 — 2026-12-29

- Allow scheduled Main cleanup to read a finalized, owner-bound proposal PR receipt before verifying its merge.

## 0.6.111 — 2026-12-29

- Define when Main’s scheduled Social pass may read an exact LinkedIn post or comment in its task tab.

## 0.6.110 — 2026-12-29

- Refresh both Coding Policy publisher pins to v0.10.144.

## 0.6.109 — 2026-12-29

- Allow reviewed PR verification during scheduled cleanup and owner card checks.

## 0.6.108 — 2026-12-29

- Authorize ACR release delivery to containers after the verified worker cutover.

## 0.6.107 — 2026-12-29

- Report failed shipping checks and defer legacy deployment while workers are busy.

## 0.6.106 — 2026-12-29

- fix(skills): clarify registration and plugin verification

## 0.6.105 — 2026-12-28

- feat(host-contracts): allow Main to delegate anonymous fare searches through the Host

## 0.6.104 — 2026-12-28

- test(host): run all Host suites in parallel and verify OneCLI rolls back port forwards when output fails (#242)

## 0.6.103 — 2026-12-28

- fix(host-contracts): verify one Navan Trips job against Admin schema 17 and bound private refusal warnings

## 0.6.102 — 2026-12-25

- feat(host-contracts): allow the fixed read-only Navan Trips read for the Work Inboxes job, stated as intent (read trips and itineraries, switch views only, confirm the owner's account) rather than exact page text

## 0.6.101 — 2026-12-25

- feat(host-contracts): add the page-intent rule so page readers express intent, not exact page text (0.6.100 is taken by #236; #238 also claims it and must take the next free version)

## 0.6.100 — 2026-12-25

- feat(memory-budget): allow an owner-approved weekly memory diet of group MEMORY.md and the auto-memory index

## 0.6.99 — 2026-12-24

- feat(tessie): bind airport parking to its return leg (schema 3)

## 0.6.98 — 2026-12-23

- docs(host-contracts): allow the Fifty macOS CI lane under the rack Mini account

## 0.6.97 — 2026-12-23

- docs(host-contracts): resolve reference paths so the skill review passes (0.6.96 reached ACR but not the Tessl registry: its skill review scored 80%)

## 0.6.96 — 2026-12-23

- feat(persona): verify current bytes only for target files

## 0.6.95 — 2026-12-21

- fix(host-contracts): final outcomes for unreadable Slack activity rows

## 0.6.94 — 2026-12-21

- feat(host-contracts): allow the reviewed Work Inboxes Slack read program

## 0.6.93 — 2026-12-20

- docs(usage-log): name the backup subscription record

## 0.6.92 — 2026-12-20

- feat(browser): contracts for asynchronous browser workers

## 0.6.91 — 2026-12-20

- fix(onecli-web): show lsof's warnings, such as a stale Time Machine share it can't stat, once and go on, instead of stopping close halfway with the Mini's forwards still up

## 0.6.90 — 2026-12-20

- feat(browser): Add a Main-only Slack voice-clip fetch contract

## 0.6.89 — 2026-12-20

- fix(host-contracts): name Main by its configured folder

## 0.6.88 — 2026-12-20

- fix(onecli-web): run the script through bash, since a Tessl install drops its executable bit

## 0.6.87 — 2026-12-20

- feat(onecli-web): open the Mini's OneCLI dashboard for the owner (web and login API ports, from the laptop or the Mini) and close it afterwards

## 0.6.86 — 2026-12-20

- fix(check-staging): name what the listing shows so the publish skill review passes

## 0.6.85 — 2026-12-20

- fix(host-contracts): bound scheduled source-read claims per task

## 0.6.84 — 2026-12-20

- docs(host-contracts): let scheduled Main read notification sources through the Host page tool with origin and resource checks before each request, including redirects

## 0.6.83 — 2026-12-16

- docs(host-contracts): add host-side `/inflight` as a named `task_occurrences` reader

## 0.6.82 — 2026-12-14

- fix(tessie): accept the v3 vault binding for running-late mail

## 0.6.81 — 2026-12-13

- Commit the ACR 0.15.0 lock policy and remove the repository-wide `.agents/` ignore rules. With `freshness: install`, the registry lock remains local runtime state.

## 0.6.80 — 2026-12-12

- Finish Navan Gmail receipts and advance Work Inboxes coverage immediately. Queue deduplicated Trips checks for after the Gmail check when the scoped task-tab route is available.

## 0.6.79 — 2026-12-12

- ACR dependency freshness is `install`: consumers install newer package versions at session start instead of only reporting them. The registry lock stays ignored by the existing `.agents/` rule until ACR writes its own lock ignore (coding-policy 0.10.83).

## 0.6.78 — 2026-12-11

- Airport parking contract v2: climate on landing. Start `climate_lead_minutes` (1–60, default five) before the airport-arrival drive block, and skip when projected charge cannot cover the drive home plus `battery_reserve_percent` (0–50, default 5) after the 2-point climate allowance. Missing settings use those defaults; a wrong type or out-of-range value holds the enrollment. The 2-point allowance and the drain-warning reserve stay fixed. The low-battery skip stays a fourth trip message.

## 0.6.77 — 2026-12-11

- Calendar-charge and running-late contracts accept drive-engine schema-1 or schema-2 blocks; unknown versions hold (jbaruch/nanoclaw#1929).

## 0.6.76 — 2026-12-07

- Define mixed v1/v2 occurrence reader compatibility and require a verified v1-writing rollback incumbent before enabling the v2 producer.

## 0.6.75 — 2026-12-07

- Release the scheduler incarnation and exact-task retained failure history contracts through ACR. Both channels declare the same release version, and ACR publication does not wait on the Tessl job.

## 0.6.74 — 2026-12-07

- Specify the already reviewed private Trips claim storage contract and keep the consumer receipt at v1.

## 0.6.73 — 2026-12-07

- Read scheduling declaration fields on demand without changing admission or review requirements.

## 0.6.72 — 2026-12-07

- Keep duplicated Tessie interface details in required references while preserving all authority and verification rules.

## 0.6.71 — 2026-12-07

- Renew the shared publisher pins while preserving publication on each merge.

## 0.6.68 — 2026-12-06

- Document the watchdog’s read-only latest-run outcome and private error handling.

## 0.6.67 — 2026-12-06

- Define the Main-only airport parking-note refusal without enabling operational intake.

## 0.6.66 — 2026-12-06

- Document the reviewed Main-only persona approval card, scoped request ingress, and exact receipt verification.

## 0.6.65 — 2026-12-06

- Document the read-only schema 33 contract for unverified send evidence. Occurrence counts remain authoritative, and optional evidence neither proves delivery nor authorizes replay (#194).

## 0.6.64 — 2026-12-06

- Define protected airport parking enrollment and notice records without enabling the producer.

## 0.6.63 — 2026-12-06

- Document the proxy's existing fallback pricing flags for usage-log readers.

## 0.6.62 — 2026-12-06

- Consolidate Tessie authority read gates and refer to the complete release-order contract.

## 0.6.61 — 2026-12-06

- Route meeting chat and run ledger directly to their installed contracts.

## 0.6.60 — 2026-12-06

- Document the anchored literal reminder precheck contract.

## 0.6.59 — 2026-12-06

- Retire the duplicate meeting-chat contract marker and keep the required policy rule.

## 0.6.58 — 2026-12-06

- Define the staged retirement of redundant meeting-chat contract metadata.

## 0.6.57 — 2026-12-06

- Document exact-JID nuke invocation and its exit-status verification limits.

## 0.6.56 — 2026-12-06

- Document when persona verification proves a reviewed merge or an explicit no-op.

## 0.6.55 — 2026-12-05

- Consolidate task-run log rule activation with the run ledger while retaining both contracts.

## 0.6.54 — 2026-12-05

- Document token usage schema 3 and the reader-first rollout.

## 0.6.53 — 2026-12-05

- Document the read-only Main dashboard contract for completed session-cap resets.

## 0.6.52 — 2026-12-05

- Clarify Host-side ACR installation and the legacy Tessl fallback without changing Mini activation.

## 0.6.51 — 2026-12-05

- Document the existing manual Calendar repair check for a matching legacy task-run log without adding access or query fields.

## 0.6.50 — 2026-12-05

- Ship `skills/host-contracts/references/session-length-state.md`, documenting the existing Main Admin session-cap monitor’s read-only access to `session_length_state`. The contract grants no new reader, mount, write, or reset authority.

## 0.6.49 — 2026-12-05

- Document opt-in continuation cycle ID readback for exact-ID tasks while preserving the legacy reply (#170).
- Document compatible meeting-chat provider reference lookup while retaining the legacy rule for this release (#171).

## 0.6.48 — 2026-12-04

- Move nuke shell semantics into the on-demand nuke skill and retain a compatibility note at the old reference path (#169).

## 0.6.47 — 2026-12-04

- Direct routine deploys through the bounded graceful drain and retain the idle-worker prerequisite for legacy bootstrap (#168).

## 0.6.46 — 2026-12-04

- Document exact-ID task readback for Main's own group. The matching installed Host contract lets a fresh, correlated reply prove persisted task state only, not execution, delivery, or permission to replay an uncertain effect (#167).

## 0.6.45 — 2026-12-04

- Define the reader-first rollout for version 2 of the available-groups snapshot. Require matching envelope and row versions, and document optional effective session caps for registered groups in the Main view (#165).

## 0.6.44 — 2026-12-04

- Allow Renovate or Dependabot to track the covered image bases and relay digest without changing the package inventory or CI checks.

## 0.6.43 — 2026-12-04

- Clarify the existing Host-bound scheduling model and exact owner-card replay rules (#161).

## 0.6.42 — 2026-12-04

- Define the read-only contract for legacy and versioned scheduled task identities before the model provenance migration.

## 0.6.41 — 2026-12-03

- Document the exact read-only Host run-ledger lookup for scheduled Socials X discovery.

## 0.6.40 — 2026-12-03

- Let the running-late poll distinguish a provider-update retry from a genuine hold.

## 0.6.36 — 2026-12-01

- Keep full Host contracts available as references without overfilling the shared agent instructions.

## 0.6.35 — 2026-12-01

- Publish NanoClaw Host through ACR alongside the legacy Tessl package.

## 0.6.34 — 2026-12-01

- docs(cadence): allow reviewed model-driven source passes (#151)

## 0.6.33 — 2026-11-30

- Document source identifiers without deployment-specific examples

## 0.6.32 — 2026-11-28

- docs(plugins): define retained staging verification handoff (#150)

## 0.6.31 — 2026-11-27

- docs(calendar): define read-only reminder history evidence (#149)

## 0.6.30 — 2026-11-26

- docs(browser): publish the host evidence reader authority (#148)

## 0.6.29 — 2026-11-26

- fix(browser): request only page targets for Sessionize capture (#147)

## 0.6.28 — 2026-11-24

- docs(host): Publish the usage log reader contract (#146)

## 0.6.27 — 2026-11-23

### Declare nightly backup outcome reads

The Main heartbeat may read the scheduled nightly backup's own typed terminal result. Use the registered group folder and keep legacy, skipped and unknown outcomes out of recovery decisions.

## 0.6.26 — 2026-11-23

### Define the rack Mini deployment contract

Publish and install this Host authority before the reviewed NanoClaw cutover. The Mini uses one deployment helper and retains three covered image inventories. Its private Chrome profile stays local and outside every backup and Git repository. Consumer CI must exercise the agent validator and the digest-pinned relay’s discovery rewrite and WebSocket round-trip. Legacy checkouts retain their existing helper, fourth inventory and browser smoke gate until cutover.

The Mini orchestrator stays out of UGOS registration and Start. Repo-root registration requires explicit legacy NAS deployment authority. Authorized NAS archive and storage projects keep their procedures. The Mini runbook retains read-only Compose preflight, relay-only recreation at cutover or after relay image or config changes, and two guarded VM rollbacks. Normal orchestrator deployment requires `deploy.sh`. Consumer CI must reject comment-only package installs and validate the shipped nginx config before any isolated loopback substitution.

## 0.6.25 — 2026-11-22

### Define the rack Mini browser handoff

The rack Mini uses native macOS Screen Sharing over the operator's Tailnet for Chrome steps that require the owner (jbaruch/nanoclaw#1474). Record the selected device, verify the existing Mac account path and observe the handoff before directing the owner to it. An approved iPhone client must prove the same account authentication. The private noVNC contract continues to govern its own deployments.

## 0.6.24 — 2026-11-22

### docs(rules): declare host authority for social's chat table reads

## 0.6.23 — 2026-11-18

- chore(renovate): drop the major update approval gate (#140)

## 0.6.22 — 2026-11-18

- chore(deps): make Renovate the only dependency scanner (#136)

## 0.6.21 — 2026-11-17

- chore(deps): bump prettier from 3.9.10 to 3.10.0 (#133)

## 0.6.20 — 2026-11-15

- chore: refresh the Tessl-generated ignore block (#134)

## 0.6.19 — 2026-11-14

- docs(rules): require agent_model and a pre-gate on new tasks (#132)

## 0.6.18 — 2026-11-09

### Retire the deployment window marker rule

`rules/deployment-marker-windows.md` becomes `rules/task-run-log-reader.md` and keeps only its Task Run Log Reader section. The deploy-window logs it described are no longer read (nanoclaw-admin#840) or written (jbaruch/nanoclaw#1329): deploy-interrupted runs are logged `killed`, and the heartbeat's exit-137 and registry-missing suppressions had nothing left to suppress.

## 0.6.16 — 2026-11-09

### Run the supply-chain pin checks in CI, not on every deploy

`snitchmd-image-floating`, `sync-cli-floating`, `os-package-floating` and `tessl-version-floating` now name CI checks in `jbaruch/nanoclaw` (`scripts/checks/`, `scripts/supply-chain-pins.test.ts`) instead of `scripts/deploy.sh` gates. They inspect tracked files, and a deploy ships only a commit that already passed CI. Rebuild-on-every-deploy requirements are unchanged.

## 0.6.15 — 2026-11-08

### Retire the construction journal authority rule (nanoclaw#1039)

The host construction journal is removed (jbaruch/nanoclaw#1308); the construction skill appends approved rows itself (jbaruch/nanoclaw-construction#10). The always-loaded `construction-journal-authority` rule and its reference described machinery that no longer exists.

## 0.6.14 — 2026-11-08

### Permit controlled facts instead of private browser error prose

NanoClaw admin's browser prechecks need useful failure history without copying driver output that may contain credentials or page content (nanoclaw-admin#773 and #821; NanoClaw#812). Requiring the original prose after every redaction correction drove an expanding credential parser. Permit the native browser boundary to retain caller-owned operation, exit and validated public error facts instead. Keep terminal failures visible/nonzero, existing aggregate-read failure payloads, fixed repair instructions and entrypoint privacy regressions. This changes no secret-handling floor, state, recovery privilege, browser actor or script authority. Other commands still retain safely redacted error output.

## 0.6.13 — 2026-11-07

### Permit delayed deployment-kill log rows

Task-run rows can be inserted after the shell closes a force-kill interval; two observed entries trailed by about one second. Permit the heartbeat's exit-137 reader to allow at most 60 seconds after that interval. Keep the recorded kill/update intervals, marker schema and strict registry-missing check intact. Name the existing unversioned task-log owner, inline schema and Main read-only reader contract under the legacy-table exception. This authority precedes the consumer fix in jbaruch/nanoclaw-admin#806.

## 0.6.12 — 2026-11-06

### Retire policy for the removed generic outbound receipt framework

Core's df47c29afea03d89f09d0583354c7bfbba3c15bc removed the unused receipt store, query tool, activation flag and origin carrier. The old host authority still required that framework, blocking ordinary post-brief mail filing and encouraging its reconstruction. Replace those stale requirements with the current native send-result contract: successful sends permit the workflow's declared progress bookkeeping; uncertain sends require inspection and no automatic replay. Delivery still grants no owner approval. Retain the real shared capacity contract, callback migration chain and active domains' permanent gates. The existing domain backup contracts are unchanged; this policy change defines no backup-format retirement or migration. No runtime, database or grant changes.

## 0.6.11 — 2026-11-06

### Permit morning-brief lock recovery from a supported interruption (#772)

Admin's morning-brief retry can reclaim its own timestamp lock when a supported canonical-task restart interval covers it, after checking the existing delivery marker and confirmed-date cursor. The host's record still means unknown completion, not worker death or successful delivery. This narrow retry policy accepts a surviving worker's late duplicate risk instead of treating every interrupted lock as live for the full stale window. The scheduler's adopted-maintenance admission stays in force; unsupported or foreign evidence supplies no takeover condition. No new state, liveness service, host cursor writer or resend permission. Authority publishes before the admin consumer; see jbaruch/nanoclaw-admin#772.

## 0.6.10 — 2026-11-06

### Clarify shared libraries versus workflow composition

Ordinary imports of stateless, co-shipped helper libraries are allowed within one plugin. The subprocess contract still applies to calling another skill's workflow or precheck. Shared helpers keep source workflows' existing authority and state ownership.

The shared inbox classifier in nanoclaw-admin#786 exposed an overly broad reading of "share data": it required a new JSON command interface around a library, then generated validation and documentation work for an interface no caller needed. This clarification covers the existing shared Jev and Gmail helper pattern without adding an execution or action privilege.

## 0.6.9 — 2026-11-03

### Removed

- The learning runtime authority: the `learning-evidence-runtime`, `learning-usage-runtime` and `learning-hints-contract` rules, their references and the `learning-evidence-runtime` skill. The learning pass is now one nanoclaw-admin script that reads messages.db and task_run_logs (jbaruch/nanoclaw-admin#709), and nanoclaw core drops the capture, views and transcript projection these rules governed (jbaruch/nanoclaw#1264).

## 0.6.8 — 2026-11-03

### Place reminders read the location snapshot (jbaruch/nanoclaw-admin#739)

`flight-assist-location` now names admin's place reminders as a second reader of `current-location.json`, so a schema change has to account for both readers. The schema and the writer stay the same.

## 0.6.7 — 2026-11-03

### Memory diet is a direct edit (jbaruch/nanoclaw#1256)

`memory-budget-policy` now lets the main agent edit its own MEMORY.md for a memory diet on an explicit main-group request, keeping moved incident text verbatim in linked reference files and never touching exempt sections. The host's plan/result/journal extraction contract is retired with its job tools. The shared budget analyzer contract is unchanged.

## 0.6.6 — 2026-11-03

### Deployment markers are plain appends (jbaruch/nanoclaw#1256)

`deployment-marker-windows` now states the contract directly: `deploy.sh` appends one schema-1 JSON line per window as the agent identity, and readers stay read-only. The 96-line reference described a private-state owner with held descriptors, legacy-history migration and archives, which jbaruch/nanoclaw#1266 replaces with plain shell; the reference is gone.

## 0.6.5 — 2026-11-02

### Fixed

- Sessionize capture no longer asks Chromium to refuse side effects on its rendered read. Chromium classes `checkVisibility` as a side effect, so every capture of a real page held with `EvalError: Possible side-effect in debug-evaluate`. The protocol fixtures could not see it because they fake the browser. Live capture of My Events now returns the complete tree. The expression stays this script's fixed read-only source, and the identity readback keeps the check.

## 0.6.4 — 2026-11-02

### Changed

- Browser profile storage is a plain private folder. The owner retired the encrypted archives, seal/restore lifecycle and profile key: nothing on the single-owner NAS needed protecting from anyone who could read the mode-0700 folder, and that machinery caused the 2026-11-01 browser outage it was meant to guard against. A lost profile now means signing in again.
- Sessionize capture selects its page by origin, since the plain relay returns real document URLs rather than origin-only metadata. Exact route identity still comes from the Runtime read.

## 0.6.0 — 2026-10-31

### Added

- Host-owned no-argument Sessionize My Events rendered capture, installed-provider
  authority and consumer lookup contract. Capture reuses one existing validated
  private browser target, reads in an isolated world and confirms target/document
  identity before returning; no navigation, account or profile operations.
- Scoped JavaScript type, format and programmatic DOM/protocol tests with weekly
  development dependency renewal. Source fixtures prove contracts; native signed-in
  capture and Conferences acceptance remain separate deployment evidence.

## 0.5.0 — 2026-10-31

### Declare cached vehicle morning-summary authority (tesla #4)

Declare the fixed main-only read aggregate and evidence limits without new enrollment, stores or effects. Bound stored historical observations separately from supported current warnings; generic active firmware coverage remains unavailable and native acceptance remains separate.

## 0.4.0 — 2026-10-31

### Declare protected version-three task inventories

Declare envelope3/row3 for retained read-only task rows, while preserving published envelope2/row2 unchanged. Require container-read-only projection data through every alias before native capability selection, with existing outgoing and own-session inputs remaining writable. Distinguish retained inventory from usable selected effect proof. Keep historical cancelled ids, accepted legacy schedule literals and actual stored timezone combinations visible without normalization, deletion, fabricated absence or effect authorization. Preserve strict selected creation, wake, watcher and cancellation bindings while updating readers before the task projection writer changes.

Complete the reader-first rollout with explicit retirement of old projection formats after every live writer produces version 3 and the compatible cohort is verified. Keep historical rows in the current envelope and independent retained reminder entries; retiring an old projection format never deletes their history or supplies absence proof.

Scope the expanded historical admission grammar to new version-3 records. Published legacy0/1 and version-2 grammars stay unchanged during compatibility; unsupported retained rows hold effect readback until the current host projection is available, without rewriting or deleting those rows.

## 0.3.0 — 2026-10-30

### Declare native floating reminder adoption (#1126 / admin #629)

Version the existing task projection as an explicit envelope2 with host-generated capability metadata and actual per-task timezones, including empty inventories. Keep legacy arrays readable and all scope, exact binding, cancellation and uncertainty gates intact. Require actual compatibility-reader deployment and old-session retirement before the writer switch. Forward the existing accepted task occurrence to prechecks and bind native once claims to that accepted UTC dispatch. Add separate versioned dispatch metadata for recurring logical dates, capturing the accepted zone before queueing instead of retagging a reminder after a timezone change. Keep capability metadata separate from owner identity, approval and effect proof; retain fallback/pinned entries without conversion. The 0.x minor bump records the cross-pipeline shape change. Source publication supplies no native acceptance or permission for a probe task, send, timezone change or vehicle effect.

## 0.2.1 — 2026-10-30

### Declare the main-only meeting chat evidence owner (#677)

Bind the registered-chat reader to installed Host identity before peer-history or native member reads. Preserve current-chat history, search-input provenance, complete context/reply coverage and unknowns without grants or sends. Publish this authority before the compatible Core producer; keep deployed genuine-main acceptance separate.

## 0.2.0 — 2026-10-29

### Use the native home clock for calendar charging (Tesla #2)

Bind charging evenings, tomorrow-drive planning and notice days to the supported native home IANA timezone. Move the Host contract to v2 and nested enrollment/charge/notice gates to schema2 with required home_timezone, while top-level policy3 and native wire1 remain unchanged. Keep legacy enrollment1 basic-policy-readable but charging-held, and discover every retained state/notice gate before effects or day lookup so legacy1 cannot reopen a notice slot. Preserve bytes without guessed migration or rekeying, install readers before new writers, and pin the separately enrolled cadence to native home. Every owner/provider acceptance and separate test requirement remains. Expose the narrow bootstrap in its auto-loaded rule and distinguish creating a missing cadence from preserving and restoring an existing task with its actual prior status. This required contract/serialized-state compatibility change takes a 0.x minor release. The doc-only v2 authority bootstrap precedes the compatible Core reader; actual writers still wait for every matching installation and native owner bindings.

## 0.1.107 — 2026-10-29

### Bind calendar charging to the existing protected Tessie owner

Define the policy 2/3 reader-first enrollment, fixed main-only planning API, measured energy and private limit/notice gates for Tesla #2. Preserve dynamic non-archived selection, current OneCLI credentials and manual controls. Keep Host-operator enrollment, source/consumer installation, vehicle/cadence proof and acceptance of the provider’s missing CAS protection separate from publication.

## 0.1.106 — 2026-10-28

### Gate outbound receipt activation on host configuration

Keep native outbound receipt production and MCP exposure disabled by default until the runtime owner records actual image, fixture and reader acceptance, then enables the normal host flag. Preserve legacy sends only for canonical globally empty receipt storage; any retained history or unavailable storage holds covered sends without replay, including after main registration changes. Retain all native receipt facts and protected backup behavior independently of public exposure; add no readiness state artifact or caller authority. Version private receipt/backup facts as2, preserving published record1 archives as nonauthorizing unknown-origin history; distinguish only a different native witnessed input after complete successful native return, while degraded public receipts and partial/error/same-input retries remain uncertain and closed.

## 0.1.105 — 2026-10-28

### Declare private deployment window records (nanoclaw#1195)

Name the canonical owner and fixed private marker paths, define transitional TSV/schema-1 dual reads and owner-only migration with exact inactive archives before atomic replacement. Require compatible Admin readers and installed byte verification before native writer rollout. Unsupported history remains an actionable unknown without rewriting logs.

## 0.1.104 — 2026-10-28

### Declare construction journal authority (nanoclaw#1039)

Define exact native owner cards, migration006/private database6 after conference2/Tasks3/Tessie4/Outbound5, permanent attempt records1 and backup5 retaining every domain. Keep dedicated OneCLI Sheets grants, positive append confirmation and recovery without replay. Retain the exact native maintenance decoration; reclaim only validated expired/cancelled unattempted drafts, preserving all live proposals and permanent gates. Synchronize shared outbound/Tessie readers to database6/envelope5 while preserving every domain and record format, and keep provisional pre-send arming atomic. Render Russian owner cards/choices/statuses and keep financial document values out of shared diagnostics through host-classified sensitive delivery. Require matching installed producer/provider and real owner/native acceptance before reporting delivery.

### Cover the construction consumer manifest (nanoclaw#1039)

Name `nanoclaw-construction` in the plugin-repository set for managed `jbaruch/*` dependencies. Retain the coding-policy SessionStart check and third-party pinning requirements. This adds one consumer path; no credential, image, or runtime authority changes.

## 0.1.103 — 2026-10-28

### Bind protected outbound receipts to the canonical fifth private migration

Name outbound migration005 after Tasks3 and Tessie4, and protected backup envelope4 with canonical envelope1–4 readers. Preserve historical outbound-shaped3/envelope2 as unsupported held evidence, existing domain gates, complete native ACK facts and no-replay claims. Declare complete persisted outbound fields and backup mapping, include installer/backup/admission paths in the rule trigger, synchronize shared Tessie ledger4 readers, and require transactional finite capacity with reserved native-ACK growth and no pruning/replay. Keep installation/native acceptance and consumer/cadence enablement separate from authority publication.

## 0.1.102 — 2026-10-28

### Govern the dedicated private browser viewer (#1127)

Authorize only first-party operator enrollment and native Tailscale node/ACME state for the noVNC viewer. Remove the proposed auth-key-cache/export dependency; retain private ownership, no credential logging, no routes/exit-node/SSH, fixed tailnet-only Serve443, Funnel/CDP prohibition and effective owner-device-only grants. Define the finite SSO/control-plane/off-network device interactions requiring real manual proof while keeping pinned-image startup, configuration/refusal, shell and filesystem behavior CI-gated. Source publication never supplies native acceptance or permission to widen grants.

## 0.1.101 — 2026-10-28

### Bind running-late delivery gates to native event identity

Declare retained record2 with literal primary-calendar/event bindings, validated keys and monotone recovery. Refuse unbound record1 stores unchanged without guessing identities or resetting consumed slots. Require the final native sending-profile check before synchronous dispatch admission; proposal and callback wire1, finite routes and the total-two-attempt budget remain unchanged.

## 0.1.100 — 2026-10-28

### Replace the Snitchmd anti-pinning exception

The actual 0.1.98 and 0.1.99 moderation checks rejected the rule that forced a floating third-party image and blocked scanner digest pins. Replace it with a reviewed immutable default, stated renewal and native compatibility requirements. Sync the source gate/default through the matching Core change; preserve explicit operator configuration and the stable authority filename. No moderation override, automatic image update, pull, deployment or native acceptance is introduced.

## 0.1.99 — 2026-10-28

### Clarify the held outbound migration reservation

The earlier outbound receipt contract described the unmerged PR1175 prototype as private database3. Actual core360 remains database2, and the owner-approved Tasks3/running-late4 source stack now occupies those versions. Mark the old outbound declaration held and require its sole owner to rebase/renumber and update the complete contract before activation; never reinterpret or reset an unknown retained store.

### Event-bound running-late delegation

Define the Tesla7 host-owned event/recipient/template approval and shared two-message budget. Separate Gmail grants, native Calendar/route revalidation and retained uncertain intents govern dispatch; agent JSON and generic owner answers grant nothing. Vehicle controls and credentials are unchanged. Source publication does not establish installed or live acceptance (nanoclaw-tesla#7).


## 0.1.98 — 2026-10-27

### Declare protected native outbound delivery receipts (nanoclaw-admin#625)

Define the fixed own-main lookup, protected pre-send intent and complete native acknowledgment contract for cited report deduplication. Bind original payload hashes, host ACK timestamps, all chunk IDs and Gmail references from validated private callback cards. Keep legacy/partial coverage and uncertain attempts explicit without automatic resend. Consumer activation still requires the matching installed producer and native acceptance; receipt lookup grants no owner-decision or send authority.

## 0.1.97 — 2026-10-26

### Preserve empty-disabled Tessie mount compatibility (nanoclaw-tesla#1)

Name the bounded opaque-mount exception: known project/private aliases stay masked, while never-provisioned disabled Tessie preserves owner-approved opaque host mounts under a mandatory quiesced retirement/provision/enablement procedure. Enabled or retained authority refuses unresolved paths even after later disablement. Empty mask bootstrap grants no vehicle or policy-write authority.

## 0.1.96 — 2026-10-26

### Honor dynamic non-archived Tessie vehicle selection (nanoclaw-tesla#1)

Declare protected policy version 2 with explicit or dynamic `non_archived` selection. Fresh inventory admits current and future active OWNER/DRIVER vehicles, derives safe aliases and shared flags, and refuses unknown metadata or ambiguous identities. Archive and rename changes take effect before new operations; completed receipt readback remains available without provider I/O. Unsupported policy versions refuse actionably without implicit migration. Wire and command-journal schemas remain version 1; installation, owner provisioning and live control acceptance remain separate gates.

## 0.1.95 — 2026-10-26

### Declare native Tessie vehicle authority (nanoclaw-tesla#1)

Publish the host-owned schema-1 request/policy/receipt contract before enabling Tesla consumers. Require protected VIN/chat roles, current registered IPC identity, existing OneCLI gateway injection of the vaulted Tessie key, fixed provider routes and host-side non-owner data projection. Private policy/journals remain hidden even while the broker is disabled. Durable intents prevent unknown-outcome replay, and actual dispatch timestamps distinguish acceptance from confirmed state. Producer merge and owner-provisioned installed/live acceptance remain separate readiness gates; this authority grants no vehicle or vault operation.

## 0.1.94 — 2026-10-26

### Declare the canonical memory-budget provider (nanoclaw#1142, nanoclaw-admin#639)

Define the fixed immutable image analyzer and its versioned metadata output for admin memory readers. Bind the one host/image policy and parser, unknown-budget refusal, dual-version maintenance results and reader-before-writer rollout. Lookup and counts grant no live memory-write authority; native image verification remains required.

## 0.1.93 — 2026-10-26

### Route learning delivery from owner replies to maintenance (nanoclaw-admin#570)

Separate the actual caller bootstrap from the continuation target. Owner replies arrive in default, while the scheduled wake resumes in maintenance; requiring the caller to already be maintenance refused every direct approval. The admin-owned schema-2 gate binds the caller UUID and exact existing promotion, then a different maintenance bootstrap performs installed readback without a new approval.

## 0.1.92 — 2026-10-26

### Preserve the installed floating-image authority (coding-policy#642)

Keep the approved snitchmd image policy at its original startup rule path with its original bytes. The 0.1.90 package landed, but its relocated reference failed install moderation. Retain the existing authority while the remaining host contracts stay on demand; no dependency, runtime or security requirement changes.

## 0.1.91 — 2026-10-26

### Bind learning update continuations to a fresh host bootstrap (nanoclaw-admin#570)

Declare the host-minted per-container bootstrap context independently of persistent SDK sessions. Bind the admin schema-2 update continuation to the version-1 native context and require a different maintenance bootstrap before final installed readback. Missing or unsupported context refuses continuation; identity supplies no approval.

## 0.1.90 — 2026-10-26

### Load host procedures when their task applies (coding-policy#642)

Retain the host ownership, credential, main-only browser, private pairing, projection trust and delivery boundaries in compact rule routers. Move the complete operation and exception contracts into the co-shipped host-contracts references, requiring explicit full reads before each affected action and refusing missing installed references. Combined native-session acceptance is tracked in coding-policy#642; no live NanoClaw configuration or role is changed by this extraction.

## 0.1.89 — 2026-10-26

### Declare the host-owned flight-assist location snapshot (nanoclaw-travel#349)

Name the existing NanoClaw producer, per-group state path and schema-1 fields as host authority. Bind travel readers to read-only validation and caller freshness, including rejection of future captures and no presence conclusion from a missing fix. This supplies the installed provider contract required before travel can use the snapshot to suppress an airport departure notice.

## 0.1.88 — 2026-10-26

### Declare private learning usage capture and projection (nanoclaw-admin#570)

Define the host-owned private-store migration and `learning_usage_v1` reader contract. Require a main-only kernel read-only companion, installed producer/reader authority, fail-closed masking even when capture cannot start, and conservative forward-only coverage. Provide a separate main-only read-only registry view for all admitted targets without loading overlay or untrusted prompts. Usage rows supply archive hints only; each archive still requires a fresh owner decision and reviewed publication.

## 0.1.87 — 2026-10-26

### Establish WhatsApp relink acceptance authority (nanoclaw#1146)

Define the host-owned fixed-account relink and private code-delivery contract. Limit the Platform-Bound Untestable Carve-Out to native WhatsApp pairing transport and owner phone approval, retain deterministic CI coverage for the surrounding controls, and require installed continuity and saved-registration acceptance before reporting live completion.

## 0.1.86 — 2026-10-25

### Agent file permissions

Add an always-applied host rule for agent-owned writes and private modes, including checkpoints, media intake, atomic replacement and recovery. Repeated root-run maintenance left agent state unwritable and private documents world-readable (#82). Require identity verification, bounded descriptor-safe repairs and actual agent access checks. The plugin's current scripts contain no live group-state writers; the NanoClaw runtime checkpoint and media producers are tracked separately for correction and deployment.

## 0.1.85 — 2026-10-25

### Declare the browser recovery notice dependency (#1129)

Add `x11-utils` to the persistent browser's approved OS-package inventory. The watchdog's owner-visible restart notice uses `xmessage`, and native acceptance can inspect its window with `xwininfo`; both binaries are supplied by that Debian package. Declaring the package directly avoids depending on its incidental presence through another desktop package.

Publish this inventory before the consumer adds the package to its Dockerfile, deploy gate and changelog together. Install the published authority before deployment. This provider change alone enables no watchdog, browser restart or network exposure; the full consumer remains in jbaruch/nanoclaw#1129.

## 0.1.84 — 2026-10-24

### Document terminal cancellation recovery (#580)

Declare the host-owned versioned native cancellation result for watcher recovery. Require a correlated definite failure and fresh unchanged own-task proof before one new attempt, preserve uncertainty and legacy clients, and retain native source-folder authorization.

## 0.1.83 — 2026-10-24

### Define watcher runtime read contracts (#580)

Declare the host-owned task and registered-group projections, their supported record versions, visibility, context variables and exact effect-proof requirements. Keep legacy task metadata readable without inventing isolated context, and require compatible readers before a writer flip. New watcher activation waits for the installed authority and actual runtime proof.

Name the image-delivered persistent-browser validator, its exact success/error contract, main-only endpoint injection and existing regression coverage. This lookup grants no additional browser access, owner identity or website action authority; saved credentials and encrypted-profile boundaries remain binding.

## 0.1.82 — 2026-10-24

### Allow isolated release test environments

Define the cross-repository rollout order for package additions: publish the approved inventory, change the consumer's gate, Dockerfile comment and changelog in one reviewed PR, install the authority before deploying. During the interval, the consumer's existing narrower set remains binding. This preserves deploy-time checks without requiring atomic commits across independently published repositories.

Add `python3-venv` to the agent image's assessed OS-package set for the main-only learning release runtime (#570). It enables source checkouts to create private Python test environments without changing the image's system interpreter. The consumer change must update `COVERED_IMAGES`, its Dockerfile package list/comment and CHANGELOG together; the existing digest/rebuild/deploy gates still apply. Publish and install this authority before deploying that consumer.

## 0.1.81 — 2026-10-24

### Complete the learning hint rollout contract

Apply the hint authority when its named source writers change, define the accepted text bounds and units, and specify a dual-reader/new-view rollout for future versions. This addresses the additional policy review that arrived during #76's merge window; no learning cadence or runtime projection is activated by the contract publication.

## 0.1.80 — 2026-10-24

### Define versioned learning hint reads

Declare the host-owned `learning_hints_v1` view and the learning collector's read-only schema, scope and refusal contract. A per-row projection version avoids changing legacy message/task writers. Publish this authority before deploying the view and enabling the compatible admin reader for nanoclaw-admin#570; hints remain untrusted and never establish evidence or approval.

## 0.1.79 — 2026-10-22

### Declare the learning evidence runtime (#570)

Own the pinned scanner installation/renewal contract and the main-only read-only transcript namespace for nanoclaw-admin#570. Consumers must bind source selection to the registered current group and keep SDK writes isolated. The runtime manifest supplies the dependency and source-view bounds; the host enables the view only for a compatible published provider.

## 0.1.77 — 2026-10-21

### Persist approved browser access with a dedicated credential boundary

Authorize website sessions and saved website passwords in the dedicated NAS browser for nanoclaw#1037. The operator explicitly requires approved access to remain autonomous across turns and restarts, approves CAPTCHA solving and retains MFA handoff. The storage contract requires authenticated encryption, unattended local key provisioning outside the project and agent mounts, consistent checkpoints and synthetic restart/recovery validation. It does not authorize an unencrypted production profile or move API credentials out of OneCLI.

Declare the existing line-oriented agent-container filter contract, its two consuming scripts and regression coverage. This keeps deployment's container enumeration compatible while excluding the persistent browser from agent cleanup.

## 0.1.76 — 2026-10-21

### Declare the persistent browser's OS packages

Cover `container/visible-browser/Dockerfile` for nanoclaw#1037 with its exact distro package set, watched-agent base alignment, canonical deploy rebuild cadence and real-image CI canary. This lets Chromium receive distro security updates while keeping the bounded runtime-package contract enforced at deployment.

## 0.1.75 — 2026-10-21

### Save mixed persona changes through a review PR

Align the persona persistence authority with the generic content-only direct-push contract. The host still direct-pushes only the two named persona files. If pending commits include another path, it saves a deterministic review branch and opens a PR instead of only refusing the update. The host returns the review URL and leaves main unchanged. Implementation ships in jbaruch/nanoclaw#1047.

## 0.1.74 — 2026-10-21

### Retire the run-ledger owner exception (#65)

Remove the temporary owner-exception sentence from `run-ledger-contract`. coding-policy#773 now recognizes runtime-owned tables and their migrations, so the existing scheduler ownership and reader contract satisfy the policy directly. The ledger schema, replay protection and reader behavior stay unchanged.

## 0.1.73 — 2026-10-20

### Credentials live in the vault (jbaruch/nanoclaw#1048)

`host-conventions` gains a section stating the vault-only rule for runtime credentials and the deploy gate that now enforces it: `jbaruch/nanoclaw` `scripts/deploy.sh` step 1b runs `scripts/check-env-credentials.py` and refuses to deploy while the NAS `.env` holds a credential-shaped variable that `scripts/env-credential-allowlist.json` does not name. The 2026-07-21 strip had left three Trakt secrets in `.env` for three months with nothing to notice; the allowlist keeps only `ONECLI_API_KEY` plus entries citing the open migration issues (#1046 Telegram, #1047 GitHub). Three narrow exceptions carry explicit preconditions: the sole `ONECLI_API_KEY` host control-plane bootstrap key in a mode-600, ignored NAS `.env` never forwarded to agents; a credential with an allowlist entry citing an open migration issue, removed when it closes; and a credential no vault injection path can carry, read by a host script from its own mode-600 env file outside the project tree while an open issue tracks migration. The standalone credential validator also gets a file-specific `common.sh` exception: it reads candidate files as data, resolves paths from CLI arguments or its checkout, performs no network operations, and tests default paths, overrides, non-execution, and deploy failure gating. OneCLI 2.14 offers no secret read-back and injects only headers and paths, so the Trakt refresh secrets, sent in the OAuth request body, cannot live in the vault until it has generic OAuth (jbaruch/nanoclaw#1051). `ugos-compose-projects` and `add-ugos-project` now tell `.env` configuration apart from credentials, which go to the vault.

## 0.1.72 — 2026-10-20

### Promotion reviews follow PR events

The promote skill now describes the opened and synchronize events that start the independent Codex policy and Claude quality reviews. The promotion scripts no longer summon reviewers directly (jbaruch/nanoclaw#1059). It also distinguishes PR-time CI from the post-merge publisher, replacing the obsolete claim that plugin PRs have no CI checks.

## 0.1.70 — 2026-10-20

### Retire Copilot review (jbaruch/coding-policy 0.5.0)

coding-policy 0.5.0 replaced Copilot with an isolated Claude code-quality reviewer that runs from the central fleet beside the Codex policy reviewer, posting as `jbaruch-claude-reviewer[bot]`; Copilot is no longer requested or awaited. Rule `copilot-nudge-after-10min` is removed: there is no Copilot request left to nudge, and the Claude lane starts with every fleet dispatch. `ship-code`, `extract-to-overlay` and `persona-persist-direct-push` now name the Codex and Claude reviewers.

## 0.1.69 — 2026-10-19

### Add the run-ledger contract (jbaruch/nanoclaw#1024)

New rule `run-ledger-contract`: the authority-of-record for `task_occurrences`, the host's scheduled-run ledger, which the admin plugin's heartbeat precheck and system-audit now read. The policy reviewer found no documented writer/reader contract for a host-owned table those skills consume, and the table had no per-record version. jbaruch/nanoclaw state migration 24 adds `schema_version`; this rule names the owner, the schema of record, every field's presence and meaning, the readers and what each does with an unreadable ledger or a row of another version, and the cross-pipeline rollout a later bump follows. The rule is scoped (`applyTo:`) to the ledger's writer, migrations and two readers. `coding-policy: stateful-artifacts` names only an owner skill, and no skill owns a host-runtime table; an operator owner exception covers the gap until jbaruch/coding-policy#773 amends the rule.

## 0.1.67 — 2026-09-15

### Split incoming-update instructions (#61)

Give remote verification, retired-target replacement, reviewed merging, and private-content preservation separate bullets. Their conditions and requirements remain unchanged.

## 0.1.66 — 2026-09-12

### Retire the public fork workflow

Remove `sync-to-public` and the public shipping phase now that the public fork no longer exists. `ship-code` ends with the private PR lifecycle and delegates its review and merge gates to `release`. Rename `update-from-public` to `update-from-upstream`, pulling `qwibitai/nanoclaw` directly into a reviewed private update branch before deployment. Update repository safety rules, the manifest, README, and overlay extraction guidance to match. Upstream contributions still require explicit authorization.

## 0.1.65 — 2026-08-30

### `promote` Step 3 and Step 4 stop restating script internals (`#58`)

Two advisory findings the policy reviewer raised on `#57`, deferred at the time because `coding-policy: review-severity` says a lone advisory never earns its own re-review round. Both were in the same file, so one round closes them.

Step 3's walkthrough narrated `promote-from-host.sh` end to end — the placement validation, the cross-plugin duplicate check, the `tessl skill review --optimize --yes` pass, the `promote/<timestamp>-<plugin>-<hex>` branch shape, the PR creation, and the GraphQL `requestReviews` summon. `coding-policy: script-as-black-box` gives the skill the inputs, the output shape, and the exit conditions, and leaves the logic to the script. The step now carries the `TILE_NAME` + scope-argument contract, the `PR opened: <url>` / `Branch: <name>` stdout shape, and what a non-zero exit means, then points at `scripts/promote-to-tile-repo.sh`'s header in `jbaruch/nanoclaw` — the script `promote-from-host.sh` wraps, and where that logic actually lives.

Step 4's "never hand-roll the review watch" paragraph explained how `watch-pr-reviews.sh` resolves each gating bot's latest verdict by login and owns its poll interval and give-up budget. That is the script's decision predicate, restated in prose that can drift from it. The directive stays and the predicate moves to a pointer at the script's header.

Doc-only; no step renumbering, no behaviour change.

## 0.1.64 — 2026-08-28

### Restructure `promote` and `reconcile`, and stop gating promote on Copilot (`#57` review)

Both skills were touched by the vocabulary sweep, which put them in scope for the policy reviewer. It found six blocking violations, four of them substantive rather than formatting:

`promote` Step 4 made **Copilot review the pre-merge gate** — "Never merge before Copilot clears", repeated in the non-negotiables. `coding-policy: review-severity` says Copilot findings are always advisory regardless of the state Copilot posts, and Copilot never gates. The gate is now the policy reviewer's posted verdict plus the local `tessl skill review --optimize` pass.

`promote` Step 6 watched the publish with `gh run list --repo jbaruch/<plugin> --limit 1` and confirmed success from "a version bump visible in the registry". That is the exact hand-rolled shape `rules/post-merge-publish-watch.md` — a rule in this same plugin — forbids: `--limit 1` watches whichever run is newest, not the run this merge started, and a visible bump is one conjunct of a three-part contract that also requires a pre-merge registry baseline and a moderation clear. It now delegates to `Skill(skill: "release")` Step 7. The skill had been contradicting its own repo's rule.

Both skills gain the sequential execution-mode preamble and flat `## Step N — Title` numbering with explicit continuations, per `coding-policy: skill-authoring`. `promote`'s phases become Steps 1–7; `reconcile`'s prose sections become a run / fix / re-run loop that terminates on exit `0`.

Copilot's four advisories are folded in rather than deferred, since a blocking round was already in flight: every place the prose now says "plugin" beside a protected token that still says "tile" says so explicitly — `--tiles-only`, `TILE_NAME`, `reconcile-tiles.sh`, `/verify-tiles`, and the `staging/{tile-name}/` path segment. The reviewer's point was that an operator reading the swept prose could invent a renamed flag that does not exist. `reconcile` and `promote` carry the caveat in their `description:` frontmatter too, which is where an agent looks first.

`.github/workflows/publish.yml` gains its missing trailing newline.

A third round collapsed `promote`'s middle. `coding-policy: ci-safety` routes the pre-merge review watch through `skills/release/watch-pr-reviews.sh` alone — it resolves each gating bot's latest verdict by login and owns its poll interval and give-up budget — and the rewritten Step 4 was still doing it with `gh api .../reviews`, re-inventing those as agent guesses against a snapshot where an empty array and "has not posted yet" are indistinguishable. Splitting the merge from its publish confirmation was also wrong in the other direction: `Skill(skill: "release")` is one end-to-end workflow, so directing the agent into its Step 7 separately is an invalid continuation that can duplicate release work. Steps 4 through 7 are now a single Step 4 that invokes `release` once and branches on what it returns, leaving `promote` responsible for the two things `release` cannot know — that fixes go into NAS staging rather than the plugin clone, and that the watch is never hand-rolled. Six steps, down from nine.

A second review round found four more contract violations in `promote`, all of them inherited rather than introduced. The review-fetch snippets truncated every body with `.body[:200]`, which lets the workflow classify feedback it has not read — `coding-policy: reviewer-feedback-reading` requires reading each review body and inline comment in full, and a `COMMENTED` state with zero inline comments still carries a body. The queries now return complete bodies. Two steps also joined distinct actions with "and": merge-plus-confirm split into Step 6 (merge through the release skill, which captures the pre-merge registry baseline) and Step 7 (confirm the three-conjunct landing), and cleanup-plus-pickup split into Steps 8 and 9. Nothing in the repo references `promote` by step number, so the renumber has no cross-file surface.

### Sweep package-sense "tile" vocabulary to "plugin" (`#53`)

Deferred from the `tile.json` → `.tessl-plugin/plugin.json` migration (`jbaruch/nanoclaw-core#97`), which took only the unambiguous renames. The sweep covers package-sense prose in `README.md`, eight rules, and six skills — including every `description:` frontmatter, which is the agent's discovery surface, mirrored into the README table rows in lock-step.

Three of the changes are not vocabulary at all, and are the reason this was worth more than a find-and-replace:

- `extract-to-overlay` Step 3 told the agent to update `tile.json` on both sides of a migration. That file does not exist in any of the eight live plugin repos — all migrated to `.tessl-plugin/plugin.json`. `reconcile` compared versions against it too.
- `extract-to-overlay` Step 2 audited cross-skill state readers with `rg "/workspace/state/<self>/" .tessl/tiles/`. tessl installs to `.tessl/plugins/`, so that grep matched an absent directory and returned nothing — which the step reads as "no readers found", the exact condition that clears a reader-without-writer release blocker. A silent pass on the check that exists to stop a broken ship.
- `extract-to-overlay` Steps 3 and 6 told the agent to file CHANGELOG entries "under Unreleased". `coding-policy: context-artifacts` forbids that heading, and this repo purged its own back to 2026-05 in 0.1.55.

This repo's `publish.yml` display name becomes `Review & Publish Plugin`, matching the four repos that already renamed. It is safe to move because `post-merge-publish-watch` resolves the run by workflow FILE (`publish.yml`); the display name is not a contract surface. Four repos in the fleet (`nanoclaw-admin`, `nanoclaw-trusted`, `nanoclaw-travel`, and this one before the change) still carried the old name, so #53's claim that every migrated repo had already renamed was wrong.

Live contract surfaces keep the word, as #53 required: `containerConfig.additionalTiles`, `TILE_NAME`, `SOURCE_TILE` / `TARGET_TILE`, `reconcile-tiles.sh`, `tile-repo-lib.sh`, `--tiles-only`, `/verify-tiles`, and the `staging/{tile-name}/` path segments. The sweep masked each token before substituting so none of them moved.

The two rule filenames stay: `rules/overlay-tile-authoring.md` and `rules/tile-content-pipeline.md`. #53 flagged the rename as needing design because these are published identifiers other repos cite by name, and the design call is to keep them. `overlay-tile-authoring` documents authoring for entries in `containerConfig.additionalTiles`, so its name tracks a live config key rather than package vocabulary; renaming it would decouple the rule's address from the thing it describes. Their H1s stay matched to the filenames per `context-artifacts`. The prose inside both is swept where it means "package".

### Sync the `add-ugos-project` README row to its `description:`

Pre-existing drift found while mirroring the other rows: the README omitted the closing trigger clause and paraphrased the symlink path.

## 0.1.63 — 2026-08-27

### Drop `nanoclaw-orders` from the plugin-repo set

The overlay is retired (`jbaruch/nanoclaw#935` dropped its `orders` / `orders_metadata` tables, `jbaruch/nanoclaw-admin#519` removed every reader) and its repo is archived. The plugin-repo set is an authority-of-record list of manifests the `check-tessl-latest.sh` `SessionStart` hook is expected to police; naming an archived repo there points the hook's contract at a manifest nobody edits any more.

The other eight entries are unchanged, as are both requirements. README's rules-table row said the hook enforces "the nine plugin repos" and now says eight — `context-artifacts`' Post-Edit Rule Audit asks that the repo match the rule it just edited, and the count was the one place it did not.

`.cursor/` joins `.claude/` / `.agents/` / `.codex/` / `.gemini/` in `.gitignore`. It was the one Tessl consumer-side scaffolding directory missing from that list, so `git add -A` committed its generated `hooks.json` and two `.gitignore` stubs into this PR. Caught by the policy reviewer.

## 0.1.62 — 2026-08-18

### Fix — typed cross-skill references in `extract-to-overlay`

Steps 4 and 6 named the release skill in prose ("the release skill's Step 7") after 0.1.61 rewrote them to delegate the release contract. `coding-policy: skill-authoring` Typed Calls requires cross-skill references in the typed `Skill(skill: "name")` form so the dependency stays machine-recognizable; both now read `Skill(skill: "release")` Step 7, matching the typed `ship-code` reference two lines above them.

The fleet reviewer posted these findings while the 0.1.61 merge was in flight, so they land here rather than on `#51`.

`post-merge-publish-watch` also splits one bullet that carried two directives.

## 0.1.61 — 2026-08-18

### Rule — the publish watch matches the workflow file, not its display name

`post-merge-publish-watch` matched the post-merge run by display name (`--workflow 'Review & Publish Tile'`). The tile→plugin rename split that name three ways across the fleet, so the match silently found nothing on the repos that moved — `jbaruch/nanoclaw-media` reported `NO PUBLISH RUN FOUND` for a run that had already succeeded. The rule now passes the workflow FILE, `publish.yml`, which is stable across the rename; an unresolvable file argument exits non-zero rather than returning an empty list that reads as a clean pass.

Reviewing the fix surfaced the larger gap: the rule hand-rolled a watch the fleet already owns. `coding-policy: ci-safety` defines a three-conjunct release contract — run `success`, registry advance past a pre-merge baseline, moderation cleared — implemented in `coding-policy` `skills/release` Step 7. This rule verified a `tile.json` bump and a run conclusion, neither of them a conjunct, and `extract-to-overlay` Steps 4 and 6 gated tile ordering on registry advance alone. Moderation gates `tessl install`, so both surfaces could call a version shipped while it was still install-blocked. Both now delegate to the release skill and report shipped on its confirmation.

The rule keeps only its own specialization — which identifier to pass — and is directives throughout. `.github/hooks/` joins the ignore list as tessl-generated scaffolding. This repo's `publish.yml` keeps the `Review & Publish Tile` display name in this change; 0.1.60 held that rename pending exactly this rule, and it is now unblocked rather than done — the rename itself belongs to the vocabulary sweep in `#53`.

Fixes #50. Full incident detail, the fleet-wide name/file survey, and the review history are in the PR.

## 0.1.60 — 2026-08-18

### Chore — migrate from `tile.json` to `.tessl-plugin/plugin.json` (`jbaruch/nanoclaw-core#97`)

Ran `Skill(skill: "tessl__migrate-to-plugin")`: `tessl plugin migrate` wrote `.tessl-plugin/plugin.json` at the current version (0.1.59, published from `main` while this branch was in review), `.tileignore` became `.tesslignore`, and `tile.json` is gone. The exclusion set moves across unchanged — `skills/**/tests/` and an anchored `/tessl.json` — so package contents do not move. Verified against the packed archive: `register-ugos-project.sh` ships, its `tests/` sibling does not, `tessl.json` is out. All 20 rules keep their `alwaysApply` frontmatter in the rule files themselves, which is where `jbaruch/coding-policy: rule-frontmatter` puts scope.

Only the unambiguous renames ride along: the plugin description, and `tessl tile lint` → `tessl plugin lint` in the `promote` and `extract-to-overlay` skills. The `publish.yml` display name stays `Review & Publish Tile` here. `rules/post-merge-publish-watch.md` locates the post-merge run by exact display name, so renaming the workflow in this repo would leave the published rule hunting for a string that no longer exists — the same failure `jbaruch/nanoclaw-host#50` reports and `#51` fixes by matching the workflow file instead. The rename lands once that rule stops depending on the name.

The rest of this repo's "tile" vocabulary is deferred to `jbaruch/nanoclaw-host#53`. Three reasons, and none of them is a find-and-replace: `rules/overlay-tile-authoring.md` and `rules/tile-content-pipeline.md` are published rule identifiers other repos cite by name; `rules/post-merge-publish-watch.md` is owned by in-flight `#51`; and much of the remainder is live contract rather than prose — `containerConfig.additionalTiles`, `TILE_NAME=`, `reconcile-tiles.sh`, `staging/{tileName}/` NAS paths. Issue #53 carries the full keep-list and the per-file scope.

## 0.1.59 — 2026-08-18

### Rule — the floating requirement covers `jbaruch/*`, not every dependency

`tessl-version-floating` opened by requiring every `dependencies.<tile>.version` in every NanoClaw `tessl.json` to be `"latest"`. `jbaruch/coding-policy` `dependency-management` says the narrower thing: its Runtime-Managed Manifest Carve-Out floats `jbaruch/*`, and third-party dependencies "pin normally and stay out of scope." Nine `nanoclaw*` repos ship a committed manifest pinning `finsi/codex-review@0.1.2` with every `jbaruch/*` dep floating, and the policy reviewer blocked eight companion PRs until that pin went back in. The pin is the enforced behaviour; this rule's text was the outlier, and Copilot said so on #48 against `tessl.json:7`.

The rule now scopes the floating requirement to `jbaruch/*` and names two covered sets rather than one, because they genuinely differ.

**Why `jbaruch/nanoclaw`'s two manifests still float everything.** Not grandfathering — `tessl update` does not honour a pin. It rewrites the specifier in place: a manifest pinned to `0.1.57` came back `0.1.58`, resolved state and all. Three unattended callers run it against `tessl-workspace/tessl.json` and the project-root `tessl.json` — `scripts/deploy.sh`, the orchestrator's 15-minute catch-up loop, the `tessl_update` MCP tool — none on a tree anyone reviews. A pin there is rewritten on the NAS with no commit behind it, and the next `git pull` reverts the rewrite and rolls the deployment backward against the registry. `deploy.sh` step 3b already asserts exactly this for exactly these two files, so it needs no reconciliation; the rule's wording was what had drifted away from the gate, not the other way round.

**What checks the other nine.** `deploy.sh` runs in `jbaruch/nanoclaw`'s tree and never sees those repos, which is why the divergence went unnoticed. The check is `hooks/check-tessl-latest.sh`, the `SessionStart` hook `coding-policy` ships, which flags any `jbaruch/*` dependency not at `latest` — the carve-out explicitly accepts a plugin-shipped session hook in place of a deploy gate. That makes the hook load-bearing rather than incidental, so the rule now requires every repo in the set to declare `jbaruch/coding-policy` as a dependency.

`nanoclaw-host` was the one repo in its own covered set that did not. Eight of the nine install `coding-policy`; this one authored the rules citing it as authority and installed neither the policy nor its hook, so its manifest had no deterministic check at all — the same shape as the gitignored-manifest gap 0.1.58 closed, one level up. It is now a dependency, floating at `latest`, and the hook resolves against this manifest. `tessl install` wrote `0.3.162` on the way in, which is the pin the rule's own closing section says to float before committing.

**A third-party pin does not hold itself.** The `tessl update --yes` that hook runs every session rewrites third-party pins too, the moment upstream publishes past them. `finsi/codex-review@0.1.2` has held only because `0.1.2` is still latest.

That makes the renewal automatic, which changes which half of Freshness applies. Freshness asks every pin for a renewal *mechanism*, and asks for a documented *cadence* only where no automated mechanism tracks it. README used to promise a quarterly `tessl outdated` sweep — a cadence for a pin that already had a mechanism, and one describing a chore the tooling performs unattended. Both surfaces now state the mechanism instead: the tooling bumps the pin and leaves the manifest diff in the working tree, and reviewing that diff is the renewal. Land it as its own commit rather than letting it ride along on whatever branch is open.

The rule and README carry directives only. The mechanical reasoning the reviewer moved off those surfaces — why a glob would void the carve-out, why the unattended manifests cannot hold a pin, why the session hook is load-bearing rather than incidental — is above, per `coding-policy: context-writing-style`.

`.github/hooks/` joins the ignore list. `tessl install` generates it, it points into the gitignored `.tessl/` tree, and it belongs with `.github/skills/` and `.github/mcp.json` rather than in the tree as a permanently-untracked file.

Out of scope, per the issue: the nine merged manifest PRs. They match `coding-policy` as installed. This is the rule text catching up to them.

## 0.1.58 — 2026-08-18

### Chore — commit `tessl.json` as the dependency manifest it is

`.gitignore` excluded `tessl.json`, so the repo carried no committed declaration of what it depends on, and `hooks/check-tessl-latest.sh` in `jbaruch/coding-policy` — the deterministic enforcement for the Runtime-Managed Manifest Carve-Out — took its "no manifest, not a consumer" silent no-op path every session. With nothing watching, the untracked local manifest drifted to `"mode": "vendored"` with literal version pins.

The manifest is now committed and `"mode": "managed"`. Every `jbaruch/*` dependency floats at `latest` under the carve-out; `finsi/codex-review` is third-party and stays pinned, with its renewal cadence recorded in `README.md`. The ignore file keeps the manifest out of the published package.

## 0.1.56 — 2026-08-16

### Rule — `jq` joins the agent image's recorded package set

`jbaruch/nanoclaw-travel#270` overlays the `jbaruch/tripit-api` tile onto the travel chat, and its `using-tripit` scripts parse every response with `jq`. Their shared `tripit_require` asserts `curl` and `jq` before any request, so on an image without it the skill fails at the first step rather than degrading — the agent gets a missing-tool error, not travel data.

The agent image had `curl` and not `jq`. Adding it grows the covered set, which is exactly what this rule bounds, so the two mirrors move together: `COVERED_IMAGES` in `jbaruch/nanoclaw` `scripts/deploy.sh` (authoritative, deploy-gated) and the list here (human-readable). `jbaruch/nanoclaw#925` carries the Dockerfile and the gate.

## 0.1.55 — 2026-08-03

### Rule — OS package floating carve-out (2026-08-02)

New `os-package-floating` rule, the authority-of-record for the unversioned `apt-get install` lists in all three of `jbaruch/nanoclaw`'s container images, under the OS-Package Runtime Carve-Out added in `coding-policy` #252.

The fleet reviewer raised it on `jbaruch/nanoclaw` #896, which had documented `ffmpeg` as deliberately unversioned while claiming an exception the policy did not define. Pinning it would have been worse than the gap: Debian's archive serves only the current version of a package, so `ffmpeg=<version>` resolves until the next security update supersedes it and then fails every build of that image. The pin schedules an outage rather than freezing behaviour.

Scope deliberately covers all three images rather than only the sidecar that triggered it. The agent image installs 22 unversioned packages and the orchestrator 7 — same shape, same reasoning — and a rule naming only `ffmpeg` would have left the larger surface undocumented while looking complete.

CHANGELOG stamping is switched on in the same change, because the reviewer's remedy for the forbidden `## Unreleased` bucket only works with it: the reusable publish workflow has always carried a stamp step, and this repo's caller never passed `stamp-changelog: true`, so un-headed entries would have stayed un-headed forever. The two entries whose versions the registry confirms are stamped directly (`0.1.54` published 2026-07-28, `0.1.53` on 2026-07-27); everything older is grouped under `## 0.1.52 and earlier` rather than left sitting under a heading it does not belong to. Those older entries keep their own dates and are not retro-mapped — that would take per-entry archaeology this change does not attempt.

Published as `coding-policy` 0.3.131, not 0.3.130 — an unrelated `response-clarity` change took that number while this sat, and the rule's citation was corrected to match rather than left pointing at the wrong release.

The gate earned its keep before it shipped: the first run against the real tree flagged `gh` in `Dockerfile.orchestrator`, which a hand-read of the apt blocks had missed because that image installs it in a second `apt-get install` after adding GitHub's repo. A prose-only rule would have carried that omission indefinitely.

What keeps it bounded is the pair of conditions the carve-out demands. The base image must stay pinned, because the distro release is what makes "current in trixie" a bounded range; a base moved to `:latest` voids the exemption for that image. And `deploy.sh` step 3b-quater fails on an unpinned base or on any package outside the recorded set, so adding one is a reviewed edit to `COVERED_IMAGES` rather than a silent one-line growth.

## 0.1.54 — 2026-07-28

### Rule — sync CLI floating carve-out

New `sync-cli-floating` rule. `jbaruch/nanoclaw`'s agent image installs `jbaruch/reclaim-tripit-timezones-sync`, which was pinned to a tag per `coding-policy: dependency-management` Pinning. The package gained OneCLI gateway support on 2026-07-10 — the support that container needs, since the `GOOGLE_*` OAuth trio left it in the #638 native-Google migration — and no tag was cut for those commits. Renovate's github-tags manager had nothing newer to propose, so the pin read as current while the deployed CLI created zero OOO blocks for 19 days.

Both repos are the same operator's, and the package's only consumer is that Dockerfile, so the pin was not standing between the consumer and unreviewed upstream change. It was holding the consumer on a build that predated a fix written for it. This rule is the authority-of-record for unpinning it, under the First-Party Co-Shipped Dependency Carve-Out added in `coding-policy` #250.

The deploy gate runs in `scripts/deploy.sh` rather than only in CI because the gate exists to keep a pin off the NAS, and a deploy can be driven from a working tree CI never saw — rationale that lives here rather than in the rule body.

The pin's failure mode is what makes this worth a rule rather than a commit message: the package gained OneCLI support on 2026-07-10 with no tag cut, Renovate's github-tags manager had nothing to propose, and the agent image kept a build that created zero OOO blocks for 19 days while the timezone half of the same sync kept working normally. Nothing was red. That incident detail lives here rather than in the rule body per `coding-policy: context-writing-style`.

The rule carries two enforcement obligations rather than one. The familiar one is the deploy gate: `verify_sync_cli_floating` in `scripts/deploy.sh` fails on any `#<ref>` specifier, mirroring the `snitchmd-image-floating` and `tessl-version-floating` gates. The second is specific to a Docker-layer dependency — the `ADD` of the upstream commit JSON above the `RUN`, without which BuildKit serves the cached layer forever and "unpinned" quietly means "whatever the last rebuild fetched". A floating reference behind a layer cache is a pin nobody can read, so the gate checks for the trigger too, not just the absence of a specifier.

## 0.1.53 — 2026-07-27

### Rule — snitchmd image floating carve-out

New `snitchmd-image-floating` rule. `jbaruch/nanoclaw`'s `fetch_markdown` handler has always defaulted its sidecar image to the floating tag `syabro/snitchmd:latest`, with the reasoning sitting in a code comment beside the constant — which is not where `coding-policy: dependency-management` looks. The fleet policy reviewer flagged it on `jbaruch/nanoclaw` PR #883 (the #879 ops.ts split, which relocated the line verbatim) and correctly declined a follow-up ticket as a resolution: the rule's carve-out requires an authority-of-record rule plus deploy-time enforcement, not a promise.

This rule is that authority-of-record. It names the covered path, states why this particular dependency floats (snitchmd's value is adversarial freshness — each release carries updated CloakBrowser fingerprints, so a pin degrades toward blocked fetches as anti-bot detection advances, and a pin's renewal cadence competes with an adversary's release cadence), and requires `scripts/deploy.sh` to fail the deploy on any non-floating committed default. `SNITCHMD_IMAGE` remains the per-box escape hatch and is explicitly out of the gate's scope: environment configuration is not a committed dependency.

Enforcement lands in `jbaruch/nanoclaw` #883 as `verify_snitchmd_image_floating`, mirroring the existing `mode: managed` + `version: latest` manifest gate that `tessl-version-floating` owns.

## 0.1.52 and earlier

Entries below predate CHANGELOG stamping in this repo; each carries its own date, and mapping them to published versions would take per-entry archaeology this change does not attempt.

### Rule — persona-persist path refs follow the #845 ipc.ts split (2026-07-21)

`jbaruch/nanoclaw` PR #864 (#845 slice 6) moves the `persist_global_file` handler out of the legacy `processTaskIpc` switch into `src/ipc-handlers/ops.ts` and the persist machinery (`validateGlobalFilesToPersist`, `persistGlobalFilesToGit`, `PERSISTABLE_GLOBAL_FILES`) into the new `src/git-persist.ts`. `persona-persist-direct-push` is the authority-of-record naming those file paths, so this change updates its three `src/ipc.ts` references in lock-step per `coding-policy: context-artifacts` Surface Sync. Gate semantics unchanged — same functions, same allowlist, new home.

### Rule — cadence cap must not equal a cron-interval multiple (2026-07-17)

`overlay-tile-authoring` gains a cadence-authoring invariant: a precheck's `CADENCE` cap must not equal an exact integer multiple of the skill's cron period. The cursor stamps at run completion, so a multiple near-misses — on a weekly cron a 168h cap leaves every fire ~167.8h old and skips forever; on a daily cron an N-day-multiple slips a whole period. This is the fleet-wide bug behind `jbaruch/nanoclaw#803`, which `jbaruch/nanoclaw-admin#353`/#354 had to hand-fix twice before it was generalised. The rule prescribes sub-multiple caps with slack (`6d`/`13d` weekly, `36h`/`60h` daily), names the per-skill `near_miss` test as the author-time gate, and points at the `detectCadenceCapRace` runtime warn-not-skip net added in `jbaruch/nanoclaw` `src/cadence-registry.ts` (#803).

### Rule — persona-persist-direct-push authority-of-record (2026-06-21)

`jbaruch/nanoclaw` PR #700 (`jbaruch/nanoclaw-admin#393`) adds a `persist_global_file` IPC handler that direct-pushes the operator persona files to `main` at runtime so an operator-approved soul-searching edit survives the next `deploy.sh` `git pull` — the edit otherwise lived only in the deploy-ephemeral `/workspace/global/` mirror and was reverted every deploy. A direct push to a protected branch needs the `coding-policy: ci-safety` Content-Only Direct-Push Carve-Out, which requires an authority-of-record rule in the governing plugin naming the exact paths, why they qualify, what review the push skips, and the deterministic push-time gate. This rule is that record: it covers `groups/global/SOUL.md` + `groups/global/SOUL-untrusted.md` only, classifies them as operator persona prose (not code/rules/skills/manifests), and names the Form-B gate — `validateGlobalFilesToPersist` + the pre-push `git diff --name-only origin/main..HEAD` allowlist check in `jbaruch/nanoclaw` `src/ipc.ts`, which refuses any out-of-glob path outright. Modeled on `tessl-version-floating` (the authority-of-record for the `dependency-management` carve-out).

**Surface sync:** `rules/persona-persist-direct-push.md` (new), `tile.json` (rules entry), `README.md` (rules table).

### Rule + skill — UGOS Pro symlinked-compose-project topology (2026-05-23)

`jbaruch/nanoclaw` PR #610 (NAS-LiteLLM router) plus follow-ups #621, #623, #624, #626, #627 empirically discovered a non-obvious workflow for running a Docker Compose project on UGOS Pro / NASync while keeping the compose file in the repo as source-of-truth. The proven pattern took 4–5 rounds of mistakes to land on — each mistake's failure mode was UGOS Pro rewriting the compose file at the symlinked path and leaking secrets or UI-entered config back into the tracked repo file. A close-call on 2026-05-23 caught one such rewrite before any git contamination, motivating this rule + skill.

**New rule `ugos-compose-projects`** (always-on) codifies the contract:

- Topology — `/volume1/docker/<project>/` directory symlink to the in-repo dir; `<repo>/container/<project>/.env` → `../../.env` resolves through both layers to `~/nanoclaw/.env`; compose YAML carries `${VAR}` placeholders only and docker compose interpolates from the symlinked `.env` at spawn time
- Registration is a sudo INSERT into `/volume1/@appstore/com.ugreen.docker/db/docker_info_log.db` table `compose`; the row's `path` column points at the symlinked compose path. UGOS Pro's "Create Project" UI flow is forbidden — it rewrites the compose file at the symlinked path
- UI is Start/Stop only — never "Edit"; never paste env literals; UGOS dumps UI-entered env into the compose file's `environment:` block and the dir symlink lands those literals in the tracked repo file
- Surface sync — DB row, dir symlink, `.env` symlink, `deploy.sh` agent-kill grep predicates that match `^<project>` or `^nanoclaw-`, the consuming repo's CHANGELOG

**New skill `add-ugos-project`** walks an operator/agent through registering a new compose project: confirm `<project-name>` + `<in-repo-dir>`; run `register-ugos-project.sh` to plumb the symlinks and stage the INSERT helper on the NAS; run the printed sudo command from an interactive TTY (the script cannot run sudo non-interactively); Start the project from UGOS Pro UI; verify a Stop+Start round-trip preserves the compose-file byte count exactly (the regression-mode check that catches a UGOS UI rewrite). Five sequential steps, em-dash headings, typed cross-reference to the rule.

**New script `skills/add-ugos-project/scripts/register-ugos-project.sh`** is the deterministic plumbing per `coding-policy: script-delegation`: validates the compose file exists on the NAS via SSH, creates or verifies the `/volume1/docker/<project>` directory symlink (refuses when an existing symlink points elsewhere), creates the in-repo `.env` symlink (skipped when the in-repo dir is the repo root since `.env` is already there), writes a Python INSERT helper to `/tmp/register-ugos-<project>.py` on the NAS (with a `name` uniqueness pre-check), prints the operator-facing sudo command on stderr, and emits a JSON summary on stdout including the baseline compose byte count for Step 5's verification. Writing the helper script to a tmp file on the NAS dodges the six-level shell/Python/SQLite escape stack that direct in-script INSERT generation would require.

### Rules — plugin-evals closed-loop carve-out (2026-05-22)

`jbaruch/nanoclaw-host` claims the closed-loop automated-system carve-out in `jbaruch/coding-policy: rules/plugin-evals.md` and ships no `evals/**` scenarios. The entire `nanoclaw-*` tile family is owner-approved exempt from `plugin-evals`'s Coverage and Persistence sections — eval output has no human consumer and gates no downstream automated action. Re-introducing any consumption requires re-introducing evals first under the standard requirement.

### Rule + skill — overlay tile authoring contract and extract-to-overlay workflow

Lessons learned shipping `nanoclaw-flight-assist` (the first per-chat overlay tile under `jbaruch/nanoclaw#305`) surfaced four distinct silent-no-op failure modes in v0.1.7–v0.1.10:

- **Issue #17** (precheck wake never scheduled) — `SKILL.md` shipped without `cadence:` + `script:` frontmatter, so `cadence-registry` never provisioned a `scheduled_tasks` row. The skill installed, scripts ran, exit 0, zero data flowed. Caught only when the operator stood at Arlanda on 2026-05-20 with two live KL flights and no notifications.
- **Issue #21** (sync_tripit not scheduled) — `sync_tripit.py` shipped with a docstring claim "Run cadence: daily at ~04:00 local" but no registry entry. Each SKILL.md owns exactly one `scheduled_tasks` row; multiplexing two cadences in one skill is not supported. Fix extracted `skills/sync-tripit/` as a second skill directory.
- **Issue #20** (byAir HTTP 400) — MCP client sent `Accept: application/json` only; endpoint required `application/json, text/event-stream` per the streamable-HTTP spec. Mocked unit tests stayed green through the entire failure window.
- **Issue #18** (reader-without-writer) — `time_to_leave` consumed `/workspace/state/flight-assist/current-location.json` per `cross-tier-skill-state.md`, but the orchestrator-side writer was deferred as "follow-up host PR" in the PR body with no tracked issue. Plugin shipped silently degraded.

All four share one shape: skill exists, tile installs, env resolves, exit 0, no data flow. The broader silent-no-op pattern — `task_run_logs.status='success'` with `duration<10s` and empty result — has been observed across multiple maintenance fires; the heartbeat-crash incident is the same shape.

**New rule `overlay-tile-authoring`** (always-on) codifies the contract:

- Cadence frontmatter is mandatory (both `cadence:` + `script:` or both absent)
- One cadence per SKILL.md (second axis = second skill directory)
- Reader-without-writer is a release blocker (carve-out for ladder-fallback degraded mode with tracked writer issue + tests for both paths)
- Live-runtime verification before shipped (`scheduled_tasks` row probe + MCP/API handshake)
- Cross-skill subprocess composition (no in-process sibling imports; mount-path runtime resolution with dev-clone fallback)

**New skill `extract-to-overlay`** is the migration workflow this rule's contract executes against. Seven sequential steps: identify candidate + target, audit (cadence + state-plane + cross-skill imports for skills; scope + links for rules), move artifacts across two tile repos with full tile.json/README/CHANGELOG updates on both sides, ship target tile via `Skill(skill: "release")` from `jbaruch/coding-policy`, update per-group `containerConfig.additionalTiles` (now safe because target is in registry), ship source tile via `Skill(skill: "release")`, post-deploy live verification with cadence-conditional probes. Step ordering puts target publish before additionalTiles write (so the IPC validator accepts the new tile) and additionalTiles write before source publish (so chats don't get stranded). Conditional sub-tasks for cadence-declared vs. user-driven skill artifacts vs. rule artifacts keep all paths in one skill rather than splitting. Scoped to migrations from `nanoclaw-admin` to existing overlay tiles; brand-new overlay tile scaffolding deliberately out of scope.

Skill review: 90% (description 100%, content 77%).

### Rules — structural split of `host-conventions` per `coding-policy: context-artifacts`

Split the 11-H2 `host-conventions.md` into 8 single-concept rules per `Rules Are Prose → One concept per rule file`. Trimmed `host-conventions.md` to the three deployment-mechanics sections (deploy.sh, registry, common.sh); the other eight concepts moved to standalone rules:

- **nuke-semantics** (new) — group nuke = kill container only; never delete registrations or group folders
- **no-error-suppression** (new) — forbids `|| true`, `2>/dev/null`, empty `catch {}`, silent swallowing
- **dual-agent-coexistence** (new) — AyeAye + host agent run asynchronously; never assume the latest version or that the other's work is stale
- **staging-diff-protocol** (new) — diff/read/reason/merge before promoting staging content; "stale" = empty diff only
- **no-deferral** (new) — every session is the only session; forbidden-pattern bullets
- **boyscout-host** (new) — host agent owns the full stack; in-scope/out-of-scope split with owner's-domain carve-out
- **tile-content-pipeline** (new — replaces "Never edit tile repos directly") — staging→promote pipeline for live-NAS edits; explicitly carves out feature-branch PRs against tile repos as the same review surface, resolving the conflict between the old wording and `feedback_plugin_repo_prs_ok` agent memory
- **cross-tier-skill-state** (new) — `/workspace/state/<skill-name>/` for skills crossing trust tiers; `/workspace/group/` for tier-pinned

Trimmed `host-conventions.md` from 91 body lines (post-tier-3) to 17. Rule count: 6 → 14. Sync surfaces per `coding-policy: context-artifacts` Surface Sync: `tile.json` rules entries added; README rules table extended.

### Rules — conciseness pass per `coding-policy: context-writing-style`

Always-on rules are loaded into every agent invocation, so meta-justification prose and dated incident references inflate the per-invocation token budget for no operational gain. This pass strips that content while preserving the operative contracts. Cut content is archived here per the rule's "What to Cut → move to CHANGELOG" guidance.

- **tessl-version-floating** — dropped `## Why the exception exists` section (mechanics of `tessl update` in-place rewrites at three call sites + the `vendored`-on-gitignored-content broken-contract diagnosis + 2× `Verified 2026-04-27` and `Verified 2026-05-03` worked examples showing the 22-day pin drift on tessl-workspace and the silent rewriting between `0.1.17`/`0.2.3` HEAD and `0.1.27`/`0.3.12` NAS for the project-root manifest). Cut the "Reproducibility is sacrificed by design — the orchestrator is a single deployment we control end-to-end, not a library distributed to third parties" justifying clause from `## Verify on every deploy`; cut "because the failure mode it prevents is silent runtime drift, and the deploy is the gate every change must pass through to actually take effect" trailing because-clause; cut the `Verified 2026-04-27 against the live tessl CLI:` prefix on the `## When tessl install writes a pin` section. The CHANGELOG entry above already records the pin-drift incident motivation.

- **orchestrator-dep-refresh** — dropped `## Why deploy.sh's default path goes stale` section (BuildKit cache-key mechanics + the `Reference incident 2026-05-02` worked example with image SHAs `b147e3b2…` / `c068384e…` showing the older cached image being re-tagged as `:latest`). The compact mechanics summary moved inline into `## When this rule fires`. Cut "but the verification step exists because the failure mode (silent stale dep) is invisible from the deploy script's exit code alone" trailing clause from `## Verify after refresh`. The CHANGELOG entry above already records the 2026-05-02 incident.

- **copilot-nudge-after-10min** — dropped `## Why` section (PR-UI mechanics + `Observed on 2026-04-20: four admin/core PRs had been summoned via GraphQL and sat idle for 2+ hours; posting @copilot review got a response within ~30 seconds on every one` worked example). The compact mechanics summary moved inline into the opening paragraph.

- **host-conventions** — trimmed the meta-prose preamble of `## No deferral, no laziness` ("You are a stateless service. There is no 'later', no 'another session', no 'next time.' Every session is the only session. When you see a problem, fix it now. When the user asks for something, do it now.") to one line. The "Forbidden patterns" bullet list — which is the operative content per `What to Cut → Anti-patterns buried in prose — bullet them instead` — is preserved verbatim.

- **orchestrator-dep-refresh** (new) — `Dockerfile.orchestrator` installs npm packages directly from GitHub repos (currently `jbaruch/reclaim-tripit-timezones-sync`). When the upstream GitHub repo ships a new version, BuildKit's cache for `RUN npm install -g <GitHub-repo>` does NOT invalidate — the cache key is the Dockerfile string, not the GitHub state — so a default `./scripts/deploy.sh` reports "deploy complete" while the orchestrator silently keeps running the prior dep version. A bare `docker compose build --no-cache --pull` followed by `up -d --build` is also unsafe: BuildKit retains multiple cache entries and can resurrect an older one for the second `--build` invocation, observed 2026-05-02 with `reclaim-tripit-timezones-sync` (a fresh `b147e3b2…` build was overwritten when the subsequent `up -d --build` re-tagged an older `c068384e…` cached image as `:latest`). The rule documents the operator-blessed refresh procedure (`./scripts/deploy.sh --no-cache`, added in `jbaruch/nanoclaw#463`), when to use it (only when an npm-from-GitHub dep version is the change being deployed — `--no-cache` rebuilds every layer from scratch and is wasted CI time otherwise), and a post-deploy verification step (`docker exec nanoclaw npm list -g | grep <package>`) since the failure mode is invisible from the deploy script's exit code alone.

- **post-merge-publish-watch** (new) — A tile-repo PR merge is not the same as a registry publish. The post-merge `Review & Publish Tile` workflow has its own gates (skill review at threshold 85 over the whole skill, lint, the publish action) and can fail after every PR-time check passed. This rule prescribes the watch loop, the failure-fix-republish cycle, and a two-check registry-version verification (repo `tile.json` bump AND workflow conclusion `success`) before declaring the original PR's task done.

- **tessl-version-floating** (new — supersedes the earlier `tessl-version-pin-drift` recipe; filename renamed) — `tessl-workspace/tessl.json` MUST use `"version": "latest"` for every tile, never a literal pin. The owner has approved this as a deliberate exception to `coding-policy: dependency-management`'s pin / lock-file requirement, documented in the rule body as the authority-of-record. Floating versions resolve at install / update time without rewriting the manifest, so the prior 22-day pin-drift bug between git and the running orchestrator (core 0.1.60 → 0.1.87, admin 0.1.101 → 0.1.230, etc.) is structurally impossible. `scripts/deploy.sh` verifies on each deploy that no literal pin has crept in (a `tessl install <tile>` invocation writes a pin by default, so the failure mode is real). Reproducibility is sacrificed by design — the orchestrator is a single deployment we control end-to-end, not a library distributed to third parties; for this one manifest the operational cost of pin drift dominates the value of pin-level reproducibility. `dependency-management` still applies everywhere else in the repo.

### Surface sync

- `tile.json` adds `entrypoint: README.md` per `jbaruch/coding-policy: context-artifacts`.
- `README.md` and `CHANGELOG.md` introduced (none existed previously). Both will be maintained going forward as required by the policy.

The README's rules-table summaries are auto-extracted first-paragraph excerpts from each rule file. Refine them per rule when the wording is misleading; this commit is a structural bootstrap, not authored prose.
