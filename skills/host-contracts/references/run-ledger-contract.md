# Run Ledger Contract

Authority-of-record for `task_occurrences` in `/workspace/store/messages.db`, the host's scheduled-run ledger (`jbaruch/nanoclaw#1024`), under `coding-policy: stateful-artifacts`.

## Owner and schema

- Owner: the `jbaruch/nanoclaw` scheduler, through `src/db-task-occurrences.ts` and its state migrations; no container skill writes or migrates the table
- Schema of record: Core state migrations `state-022-task-occurrences.ts` (base table), `state-024-task-occurrences-schema-version.ts` (v1 record version), and `state-035-task-incarnations.ts` (additive provenance columns and index in the v2 writer candidate)
- One row per occurrence, keyed `(task_id, scheduled_for)`; `scheduled_for` is the task's `next_run` at dispatch
- A cadence-registry task's `task_id` is `cadence-registry::<group>::tessl__<skill>`
- Every timestamp is UTC ISO with milliseconds and `Z` (`2026-10-19T12:00:00.000Z`)
- Every record carries an integer `schema_version`. Version 1 is the legacy shape. Version 2 adds attempt provenance without changing the occurrence key or replay fence. Database migration 35, ledger record version 2, and the IPC history reply version 1 are independent. This defines the candidate contract, not deployed support.

## Record fields

| Field | Type | Presence and meaning |
| --- | --- | --- |
| `group_folder` | TEXT | always; the task's group when the occurrence started |
| `attempts` | INTEGER | always, 1 or more |
| `started_at` | TEXT | always; the latest attempt's start |
| `progress_at` | TEXT | NULL until the run streams output |
| `ended_at` | TEXT | NULL while `running` |
| `state` | TEXT | `running`, then `completed`, `failed`, `killed` or `unknown` |
| `error` | TEXT | NULL on `running` and `completed` |
| `delivered_message_ids` | TEXT | JSON array of channel message ids; `[]` by default |
| `unverified_sends` | INTEGER | authoritative count of send outcomes without a usable message ID; 0 by default |
| `schema_version` | INTEGER | NOT NULL, SQL default 1 even after state migration 35. The writer explicitly writes 2 when claiming an attempt with a dispatch incarnation. |
| `task_incarnation` | TEXT | Nullable, defaults to NULL. Absent before migration 35 and NULL for retained v1 rows. An attributable v2 claim stores the dispatch definition's marker. A NULL marker is never attributable, regardless of version. |

- `completed` is final; a retry restarts a `failed`, `killed` or `unknown` occurrence as `running` and counts `attempts`
- `unknown` means the host stopped before the run finished, never success

### Incarnation lifecycle (v2 writer candidate)

State migration 35 adds nullable `task_incarnation` columns to
`scheduled_tasks` and `task_occurrences`, and indexes occurrences by
`(task_id, group_folder, task_incarnation, scheduled_for)`. It assigns each
existing task definition a marker but does not backfill or relabel occurrences.
The migration and the definition's AFTER INSERT trigger generate opaque
32-character lowercase hexadecimal strings (`^[0-9a-f]{32}$`) using
`lower(hex(randomblob(16)))`. The trigger covers explicit scheduling and
cadence insertion. Updates, including cadence reconciliation that edits
`created_at`, keep the marker. Deletion and reinsertion, including recreation
after cancellation or pruning, get a fresh marker even for the same ID.
The marker is Host-owned and is not exposed in the history reply.

`beginTaskOccurrence` in `src/db-task-occurrences.ts` is the claim writer.
It stamps the dispatch marker and version 2 together when inserting or
reclaiming a row for a new attempt with a marker. Reclaiming a v1 row this
way records the new attempt, not provenance for the old one. A markerless
insert writes v1 with NULL. A markerless reclaim stores NULL and preserves the
existing version. Completed rows and restart-interrupted rows with send
evidence retain their replay protection. Progress, send accounting, terminal
writes and restart recovery update supported rows in place without upgrading
their version or assigning provenance. Auxiliary evidence record versions
are unchanged.

The candidate Host [exact-task history reader](group-ipc-snapshots.md#retained-work-evidence-failures)
scopes by task ID, stored group and current marker. It validates scoped rows
against ledger versions 1 and 2 before projecting only attributable v2
failures. Unmarked rows and earlier incarnations are outside that scope.
Other ledger readers use their own version checks and do not acquire history
or replay authority from the marker.

## Readers

- `jbaruch/nanoclaw-admin` heartbeat precheck: skips a missed-task recovery the ledger covers
- `jbaruch/nanoclaw-admin` system-audit: reports unverified sends
- `jbaruch/nanoclaw-admin` Socials: identifies the current scheduled occurrence for X discovery
- `jbaruch/nanoclaw` host-side, owner-only Telegram `/inflight` (`jbaruch/nanoclaw#1972`): reads in-scope `running` `task_occurrences` read-only, validates `schema_version` in code, and marks its running-task data unavailable on any unsupported row (other sections, including the active turn, still render)
- The compatibility revisions of these readers accept occurrence versions 1 and 2. This authorizes the named readers to interpret both versions without changing their queries, evidence scope or independent fallback behavior. Legacy installations may still accept only v1.
- A row of another version is no usable prior state for that reader, and the reader says so
- A missing table or column, or a query error, makes the ledger unreadable: heartbeat decides on the follow_me cursors alone and says so on stderr; system-audit records an `audit_errors` entry
- Readers are read-only and never migrate

### Unverified send evidence

The NanoClaw host scheduler owns `task_occurrence_unverified_sends` in the same database. `src/state-migrations/state-033-task-occurrence-unverified-sends.ts` adds the table at database schema 33 without backfilling historical counts or changing `task_occurrences.schema_version`. Evidence records have their own `schema_version` of 1. `recordTaskOccurrenceSend` in `src/db-task-occurrences.ts` increments the occurrence counter before attempting to write optional evidence. A nonblank message ID goes into `delivered_message_ids` instead. [Migration](https://github.com/jbaruch/nanoclaw/blob/9f7d33f01d137d816f2dd3f2524c6188fae6da7b/src/state-migrations/state-033-task-occurrence-unverified-sends.ts) · [Writer](https://github.com/jbaruch/nanoclaw/blob/9f7d33f01d137d816f2dd3f2524c6188fae6da7b/src/db-task-occurrences.ts#L404-L484)

| Field | Type | Presence and meaning |
| --- | --- | --- |
| `task_id`, `scheduled_for` | TEXT | required; exact parent occurrence key |
| `attempt` | INTEGER | required; parent `attempts` when evidence was recorded |
| `seq` | INTEGER | required; one-based sequence of retained rows per occurrence, bounded by the Host's `MAX_UNVERIFIED_SEND_EVIDENCE`; part of the primary key with `task_id` and `scheduled_for` |
| `sent_at` | TEXT | required; UTC ISO timestamp with milliseconds and `Z` when evidence was recorded, not a delivery timestamp |
| `chat_jid` | TEXT | required; destination chat identifier |
| `thread_id` | TEXT | NULL if absent; otherwise the thread ID stored as text |
| `sender_kind` | TEXT | required; `agent`, `swarm`, `host_notice`, `socials_cap`, `x_card` or `file` |
| `reason` | TEXT | required; `no_id`, `threw` or `empty_id` (including whitespace-only IDs) |
| `schema_version` | INTEGER | required; evidence record version 1 |

- System-audit readers must open the database with SQLite `mode=ro`, read counts from supported parent occurrences and look up optional version-1 evidence by the exact pair `(task_id, scheduled_for)` in `seq` order. Never write, migrate or backfill from a reader.
- Before database schema 33, use counts alone. At schema 33 or later, report a missing table or required column, a failed evidence query, or unsupported evidence as unavailable. Surface any readable authoritative counts alongside the diagnostic. No matching detail rows can be normal, even with a positive count, because older sends were not backfilled, writers may omit details, retention is bounded, and a failed insert does not roll back the count.
- Never derive a total from evidence rows or treat missing evidence as zero sends, confirmed delivery, or proof that nothing was sent. Evidence is diagnostic only and does not authorize a retry or replay. The parent ledger supplies the Host's replay fence.

### Calendar reminder repair

- The Admin Calendar precheck opens the native database with SQLite `mode=ro`. For each version-1 `scheduled_reminders` row, it checks for an occurrence with that row's exact `task_id`, even if the scheduled task is gone. It requires only `task_id` and `schema_version` from the ledger. A version-1 or version-2 row in any state means the scheduler claimed an attempt before delivery. Delivery remains unproven. [Scheduler dispatch](https://github.com/jbaruch/nanoclaw/blob/8da4b49ec02af1bc20e410de726f64a0234fbdc7/src/task-scheduler.ts#L863-L890)
- A matching claim, a matching legacy run log (see [Task Run Log Reader](rules/task-run-log-reader.md#calendar-reminder-repair)), a completed once-task, or a non-NULL `scheduled_tasks.last_run` or `last_result` excludes the reminder from task-drift repair. If any matching occurrence has a version other than 1 or 2 (including NULL), the precheck writes the event ID and unsupported version to stderr and holds that reminder while checking the others. Independent Calendar changes can still wake the agent. [Legacy v1-only precheck and diagnostic](https://github.com/jbaruch/nanoclaw-admin/blob/7f7193957f3a3231780c9e77eca1d08ca1933ff3/skills/check-calendar/scripts/check-calendar-precheck.py#L128-L160)
- The manual reminder removal helper checks the same exact task ID under its write transaction before clearing the reminder binding. A v1 or v2 occurrence blocks removal without proving delivery. An unknown or NULL version, missing required schema, or read failure also retains the binding.
- Missing required schema or a failed read leaves repair unavailable. The precheck reports the SQLite error on stderr and exits 1 without a wake payload. [Reader SQL and error path](https://github.com/jbaruch/nanoclaw-admin/blob/7f7193957f3a3231780c9e77eca1d08ca1933ff3/skills/check-calendar/scripts/check-calendar-precheck.py#L135-L197)
- The precheck selects candidates only. The host rechecks dispatch history for the recorded, current stable and previous stable task IDs inside the per-event write transaction, so a claim made after the precheck can still block rearming. [Host history query](https://github.com/jbaruch/nanoclaw/blob/8da4b49ec02af1bc20e410de726f64a0234fbdc7/src/host-plugins/calendar-reminders.ts#L450-L485) · [Transaction](https://github.com/jbaruch/nanoclaw/blob/8da4b49ec02af1bc20e410de726f64a0234fbdc7/src/host-plugins/calendar-reminders.ts#L795-L818)

### Socials scheduled X discovery

- The Admin Socials reader runs only for `x-poll --scheduled`, after the existing registered Main and owner identity checks. It requires the Host-provided `NANOCLAW_GROUP_FOLDER` and opens `/workspace/store/messages.db` with SQLite `mode=ro`.
- Read `scheduled_for` and `schema_version` from `task_occurrences` where `task_id` is exactly `cadence-registry::<group>::tessl__social`, `group_folder` is exactly that same group, and `state = 'running'`. Read up to two matches without filtering by version. Require exactly one match, then require version 1 or 2 and a valid UTC ISO timestamp with exactly three fractional digits and a literal `Z`. Use that exact `scheduled_for` as the occurrence key.
- Missing group identity, zero matches, multiple matches (even across versions), unsupported version, malformed timestamp, or an unreadable ledger makes scheduled X discovery unavailable. Report the reason in the poll's `unavailable` result and skip xAI discovery. Independent X DM polling continues. Manual `x-poll` does not consult the ledger or run xAI discovery.
- The occurrence key identifies a scheduler claim. It is not proof of completion, delivery, or approval. Admin owns its discovery claim in Socials state and persists it before calling xAI. An equal or older occurrence does not trigger another call. The reader never writes or migrates the Host ledger.

[Legacy v1-only Admin #1096 implementation](https://github.com/jbaruch/nanoclaw-admin/blob/3180f39f33a6432e6e8fb4fb0eae2915210bf510/skills/social/scripts/social.py#L1130-L1222)

## Rollout

The Host authority, Core runtime and Admin readers ship separately. Follow
`coding-policy: stateful-artifacts` Cross-Pipeline Schema Bumps. The compatibility contract above does not prove any installed reader accepts v2. Verify the installed readers before enabling v2 writes.

1. Publish, install and verify the Host ledger and exact-task IPC contracts.
   Keep the history consumer disabled.
2. Publish, install and verify Admin compatibility with both retained v1 and
   new v2 before enabling Core v2 writes. Check Calendar reminder
   precheck and removal, heartbeat suppression, system-audit counts and
   evidence joins, and scheduled Socials discovery. Preserve each reader's
   unsupported-version and unreadable-ledger behavior. An old reader can
   lose a heartbeat suppression, add an audit finding, hold Calendar repair,
   or skip scheduled Socials discovery.
3. Before migration 35, verify a consistent pre-migration backup. Deploy the
   rollback reader that applies migration 35 and still writes only v1. Verify
   it as the recoverable incumbent against the migrated database and retained
   versions before enabling any v2 writer. Confirm migration 35 leaves v1
   history unmarked. A schema-34 build is not a rollback target once migration
   35 has run.
4. Only then deploy the matching Core producer and MCP runner. Verify marked
   claims write v2 and installed readers handle a mixed ledger. Verify the private exact-ID reply,
   unchanged legacy shape and unavailable paths before enabling the history
   consumer.

For rollback, disable the history consumer first. If the producer must be
reverted, stop v2 claims and use a Core build verified against the migrated
database and retained versions. Keep v1/v2 readers installed while any v2
rows remain. Do not relabel v2 as v1, strip provenance, or remove the migration
to force a downgrade. Reverting binaries alone does not undo the migration
or make a v1-only build safe. A full rollback to v1-only requires compatible
state established through the owner's recovery procedure, with the replay
fence preserved, before reverting readers.

## Browser jobs

Associate jobs with the exact incarnation, occurrence, attempt and container under the browser contract. Ordinary occurrence semantics still apply. Missing results grant no termination or replay proof. See [Asynchronous browser workers](browser-profile-storage.md#asynchronous-browser-workers).
