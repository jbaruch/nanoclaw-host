---
alwaysApply: false
applyTo: "src/usage-log.ts, src/usage-retention.ts, src/subscription-limits.ts, docs/usage-log-schema.md, skills/daily-spend-rollup/** — when writing, expiring or reading the runtime usage log"
---

# Usage Log Reader

## Owner and Source

- The NanoClaw credential proxy is the sole writer of `logs/usage.jsonl`.
- The schema of record is `jbaruch/nanoclaw` `docs/usage-log-schema.md` and `src/usage-log.ts` (`UsageRecord`, `SubscriptionUsageRecord`, `appendUsageRecord`).
- This log contains historical observations under coding-policy's Append-Only Runtime Telemetry contract. Its only actions are informational reports and notices.

## Records

- Token rows have no `kind` and carry `ts`, attribution, counters and `cost_micro`. Absence of `schema_version` denotes legacy token schema 0. Token schema 3 adds optional per-request `effort` (`low`, `medium`, `high`, `xhigh` or `max`). It records the requested level, not the provider's effective effort. An absent value is unknown. Admin readers do not need `effort` to read the row or calculate spend.
- The existing proxy writer already emitted the optional booleans below on unversioned token records, before versioned appends were introduced, and retains them on versioned token records. This documents existing observations without changing any record shape, writer, version, or retained bytes. Readers may encounter `cost_approximate` and `cost_unknown`. The writer emits `cost_approximate: true` when it uses fallback pricing and additionally emits `cost_unknown: true` when no price family is known and the last-resort price is used. Absent flags mean not flagged, not proof of an exact price. `cost_micro` remains the recorded estimate. Subscription rows do not carry these fields.
- Subscription quota snapshots remain schema 1 only, with `kind: "subscription"`, `observed_at`, `http_status` and at least one recorded utilization window. The Host subscription limits reader is unchanged and does not derive quota from token rows.
- Install and verify both compatible Admin readers (daily spend and subscription usage) before deploying or enabling the runtime writer that emits token schema 3. Both readers accept token schemas 0–3 so retained history stays readable. See Admin's `skills/daily-spend-rollup/references/usage-log.md` for the reader rollout.
- The main Admin mount `/workspace/proxy-logs/usage.jsonl` is read-only. Unsupported kinds and versions supply no invented observation.

## Expiration

- The owner may expire complete recognized records strictly older than 90 days and recognized records lacking a date. Token schemas 0, 1 and 3 use `ts`. Schema 2 is reader-compatible for historical task attribution but is reserved and not emitted by this writer. Owner retention preserves schema 2 rows rather than newly expiring them. Subscription schema 1 uses `observed_at`.
- Preserve records at the cutoff, unknown versions and partial frames. Preserve the bytes and order of all retained records.
