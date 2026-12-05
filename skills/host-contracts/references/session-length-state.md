# Main session length state readback

Contract: session-length-state-host-v1

The fixed installed `jbaruch/nanoclaw-host` reference at
`skills/host-contracts/references/session-length-state.md` documents only the
existing Main Admin `session-cap-monitor` reader
(`skills/session-cap-monitor/scripts/cap-snapshot.py`). NanoClaw's orchestrator
owns the table, writes and migrations. [Schema migration](https://github.com/jbaruch/nanoclaw/blob/647a4bab72b107b81b0ca76fed1b1f1038259dca/src/state-migrations/state-011-session-length-cap.ts)
· [Owner implementation](https://github.com/jbaruch/nanoclaw/blob/647a4bab72b107b81b0ca76fed1b1f1038259dca/src/db-session-length-cap.ts)

Read only `session_length_state` through Main's existing Host-provisioned
`/workspace/store/messages.db` using SQLite URI `mode=ro`. The connection is
read-only, not the underlying Main mount. Neither the filtered untrusted store
nor a path override supplies authority. This contract grants no new reader,
mount, IPC, write, migration, reset or policy authority. [Mount wiring](https://github.com/jbaruch/nanoclaw/blob/647a4bab72b107b81b0ca76fed1b1f1038259dca/src/volume-mounts.ts#L636-L654)

| Column | SQLite type and insert default | Meaning |
| --- | --- | --- |
| `group_folder` | `TEXT NOT NULL`, no default | Exact registered folder key for grouping and configured-cap matching |
| `session_name` | `TEXT NOT NULL`, no default | Session slot. With `group_folder`, forms the composite primary key |
| `total_input_tokens` | `INTEGER NOT NULL DEFAULT 0` | Cumulative recorded `usage.input_tokens`, in tokens. Not billed usage or current context size |
| `turn_count` | `INTEGER NOT NULL DEFAULT 0` | Number of recorded assistant turns with usage |
| `marked_for_reset` | `INTEGER NOT NULL DEFAULT 0` | `0` unmarked, `1` pending. Does not prove a completed reset or its cause |
| `last_updated_at` | `TEXT NOT NULL`, no default | Host UTC ISO-8601 timestamp with milliseconds. A normal cap mark does not advance it |

Insert defaults do not fill absent rows or failed reads. Migration 020 adds a
private handoff field without changing these six columns. Session IDs, handoff
text, reset reason and cap, `started_at` and row `schema_version` are out of scope.
Configured caps are not part of this table. An Admin reader that displays
configured caps from the separate Main projection follows the Host Available
Groups Projection contract. That projection provides neither these usage
counters nor pending marks.

Treat each query as a point-in-time read. The owner records usage as turns
complete and may consume or replace rows between reads. Pending marks are
not completed resets. A report may count marks currently present and label
its chosen scope and time window, but cannot reconstruct reset history
from this table.

An absent table in an otherwise readable store takes the existing dashboard
no-rows path. A missing or unreadable database or failed query (including a
missing required column) reports a diagnostic on stderr and exits `2` before
dashboard publication. Neither path proves zero resets. The reader never
initializes, migrates, backfills, writes or substitutes the database. [Admin failure handling](https://github.com/jbaruch/nanoclaw-admin/blob/2c3e9b2e44959b064060450113836e339a535a7d/skills/session-cap-monitor/scripts/cap-snapshot.py#L423-L438)
