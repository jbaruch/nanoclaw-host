# Main session cap reset event readback

Contract: session-cap-reset-events-host-v1

This `jbaruch/nanoclaw-host` reference is for the existing Main Admin
`session-cap-monitor` dashboard reader (`skills/session-cap-monitor/scripts/cap-snapshot.py`)
only. NanoClaw's orchestrator owns `session_cap_reset_events`, its writes and
its migrations. State migration 032 creates the table. The Host writes event
row `schema_version` `1`, independent of Admin's dashboard payload version.
[Schema migration](https://github.com/jbaruch/nanoclaw/blob/63eafc37e14ed6b0a0b9ad90dc682e66af73ae4a/src/state-migrations/state-032-session-cap-reset-events.ts)
· [Owner implementation](https://github.com/jbaruch/nanoclaw/blob/63eafc37e14ed6b0a0b9ad90dc682e66af73ae4a/src/db-session-length-cap.ts#L186-L230)

Use Main's existing Host-provisioned `/workspace/store/messages.db` with
SQLite URI `mode=ro`. The connection is read-only, not the underlying mount.
Neither the filtered untrusted store nor a path override supplies authority.
Check table and column presence as needed and select only these four columns
for counts by exact folder. Do not use `SELECT *`, read `id`, `session_name`,
`cap` or the private `previous_session_id`, or join to recover session IDs.
This grants no new reader, mount, IPC, write, migration, reset or policy authority.

| Column | SQLite type and insert default | Meaning |
| --- | --- | --- |
| `group_folder` | `TEXT NOT NULL`, no default | Exact registered folder key for grouping |
| `reason` | `TEXT NOT NULL`, no default | Completed `token_cap` or `turn_cap` reset |
| `reset_at` | `TEXT NOT NULL`, no default | Host UTC ISO-8601 timestamp with milliseconds (`Z`) when the pending cap reset was consumed |
| `schema_version` | `INTEGER NOT NULL`, no default | Event row format. Admin accepts only `1` |

The Host inserts an event in the same transaction that consumes the pending
`session_length_state` row. Pending marks, manual clears and tool-reference
recovery are not completed cap resets. There is no backfill. Read both tables
in one SQLite read transaction when reporting both, but keep their measures
separate. `marked_for_reset` and `last_updated_at` retain their meanings under
the [session length state contract](session-length-state.md). Count one per
version-1 `token_cap` or `turn_cap` event using `reset_at` in
`(snapshot time − 7 days, snapshot time]`, with both bounds derived from the
same UTC snapshot time.

In a readable store, an absent event table or missing required event columns
makes completion counts unavailable (`completed_resets_7d` is `null`). A row
with an unsupported version or unusable timestamp that cannot be ruled out of
the window makes that folder incomplete (`incomplete_reset_groups`). If a
potentially countable row cannot be assigned to a folder, completion counts
are unavailable for the snapshot. Do not count unusable rows or treat
unavailable or incomplete data as zero. A complete read with no matching
events means zero recorded completions for that scope and window. A missing or unreadable
database or a failed SQLite query reports a diagnostic on stderr and exits `2`
before dashboard publication. The reader never initializes, migrates,
backfills, writes or substitutes the database.
