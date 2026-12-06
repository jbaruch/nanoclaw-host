# Run Ledger Contract

Authority-of-record for `task_occurrences` in `/workspace/store/messages.db`, the host's scheduled-run ledger (`jbaruch/nanoclaw#1024`), under `coding-policy: stateful-artifacts`.

## Owner and schema

- Owner: the `jbaruch/nanoclaw` scheduler, through `src/db-task-occurrences.ts` and its state migrations; no container skill writes or migrates the table
- Schema of record: `src/state-migrations/state-022-task-occurrences.ts` and `state-024-task-occurrences-schema-version.ts` in `jbaruch/nanoclaw`
- One row per occurrence, keyed `(task_id, scheduled_for)`; `scheduled_for` is the task's `next_run` at dispatch
- A cadence-registry task's `task_id` is `cadence-registry::<group>::tessl__<skill>`
- Every timestamp is UTC ISO with milliseconds and `Z` (`2026-10-19T12:00:00.000Z`)
- Every record carries `schema_version` 1; a shape change bumps it in a new state migration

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

- `completed` is final; a retry restarts a `failed`, `killed` or `unknown` occurrence as `running` and counts `attempts`
- `unknown` means the host stopped before the run finished, never success

## Readers

- `jbaruch/nanoclaw-admin` heartbeat precheck: skips a missed-task recovery the ledger covers
- `jbaruch/nanoclaw-admin` system-audit: reports unverified sends
- `jbaruch/nanoclaw-admin` Socials: identifies the current scheduled occurrence for X discovery
- Each reader names the versions it accepts and counts only rows of those versions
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

- The Admin Calendar precheck opens the native database with SQLite `mode=ro`. For each version-1 `scheduled_reminders` row, it checks for an occurrence with that row's exact `task_id`, even if the scheduled task is gone. It requires only `task_id` and `schema_version` from the ledger. A version-1 row in any state means the scheduler claimed an attempt before delivery. Delivery remains unproven. [Scheduler dispatch](https://github.com/jbaruch/nanoclaw/blob/8da4b49ec02af1bc20e410de726f64a0234fbdc7/src/task-scheduler.ts#L863-L890)
- A matching claim, a matching legacy run log (see [Task Run Log Reader](rules/task-run-log-reader.md#calendar-reminder-repair)), a completed once-task, or a non-NULL `scheduled_tasks.last_run` or `last_result` excludes the reminder from task-drift repair. If any matching occurrence has a version other than 1, the precheck writes the event ID and unsupported version to stderr and holds that reminder while checking the others. Independent Calendar changes can still wake the agent. [Precheck query and diagnostic](https://github.com/jbaruch/nanoclaw-admin/blob/7f7193957f3a3231780c9e77eca1d08ca1933ff3/skills/check-calendar/scripts/check-calendar-precheck.py#L128-L160)
- Missing required schema or a failed read leaves repair unavailable. The precheck reports the SQLite error on stderr and exits 1 without a wake payload. [Reader SQL and error path](https://github.com/jbaruch/nanoclaw-admin/blob/7f7193957f3a3231780c9e77eca1d08ca1933ff3/skills/check-calendar/scripts/check-calendar-precheck.py#L135-L197)
- The precheck selects candidates only. The host rechecks dispatch history for the recorded, current stable and previous stable task IDs inside the per-event write transaction, so a claim made after the precheck can still block rearming. [Host history query](https://github.com/jbaruch/nanoclaw/blob/8da4b49ec02af1bc20e410de726f64a0234fbdc7/src/host-plugins/calendar-reminders.ts#L450-L485) · [Transaction](https://github.com/jbaruch/nanoclaw/blob/8da4b49ec02af1bc20e410de726f64a0234fbdc7/src/host-plugins/calendar-reminders.ts#L795-L818)

### Socials scheduled X discovery

- The Admin Socials reader runs only for `x-poll --scheduled`, after the existing registered Main and owner identity checks. It requires the Host-provided `NANOCLAW_GROUP_FOLDER` and opens `/workspace/store/messages.db` with SQLite `mode=ro`.
- Read `scheduled_for` and `schema_version` from `task_occurrences` where `task_id` is exactly `cadence-registry::<group>::tessl__social`, `group_folder` is exactly that same group, and `state = 'running'`. Read up to two matches without filtering by version. Require exactly one match, then require version 1 and a valid UTC ISO timestamp with exactly three fractional digits and a literal `Z`. Use that exact `scheduled_for` as the occurrence key.
- Missing group identity, zero matches, multiple matches (even across versions), unsupported version, malformed timestamp, or an unreadable ledger makes scheduled X discovery unavailable. Report the reason in the poll's `unavailable` result and skip xAI discovery. Independent X DM polling continues. Manual `x-poll` does not consult the ledger or run xAI discovery.
- The occurrence key identifies a scheduler claim. It is not proof of completion, delivery, or approval. Admin owns its discovery claim in Socials state and persists it before calling xAI. An equal or older occurrence does not trigger another call. The reader never writes or migrates the Host ledger.

[Admin #1096 implementation](https://github.com/jbaruch/nanoclaw-admin/blob/3180f39f33a6432e6e8fb4fb0eae2915210bf510/skills/social/scripts/social.py#L1130-L1222)

## Rollout

- Owner and readers ship through separate pipelines: the host deploy and the admin plugin publish
- A version bump follows `coding-policy: stateful-artifacts` Cross-Pipeline Schema Bumps
- On a version bump, heartbeat can drop a suppression, system-audit can add a finding, Calendar holds reminders with unsupported occurrences, and Socials reports scheduled X discovery unavailable for an unsupported occurrence.
