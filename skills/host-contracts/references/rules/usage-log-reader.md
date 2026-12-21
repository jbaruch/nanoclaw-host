---
alwaysApply: false
applyTo: "src/credential-proxy.ts, src/usage-log.ts, src/usage-retention.ts, src/subscription-limits.ts, docs/usage-log-schema.md, skills/daily-spend-rollup/** — when writing, expiring or reading the runtime usage log"
---

# Usage Log Reader

## Owner and Source

- The NanoClaw credential proxy (`src/credential-proxy.ts`) is the sole writer of `logs/usage.jsonl`.
- The schema of record is `jbaruch/nanoclaw` `docs/usage-log-schema.md` and `src/usage-log.ts` (`UsageRecord`, `SubscriptionUsageRecord`, `appendUsageRecord`).
- This log contains historical observations under coding-policy's Append-Only Runtime Telemetry contract. Its only actions are informational reports and notices.

## Records

- Token rows have no `kind` and carry `ts`, attribution, counters and `cost_micro`. Absence of `schema_version` denotes legacy token schema 0. Token schema 3 adds optional per-request `effort` (`low`, `medium`, `high`, `xhigh` or `max`). It records the requested level, not the provider's effective effort. An absent value is unknown. Admin readers do not need `effort` to read the row or calculate spend.
- The existing proxy writer already emitted the optional booleans below on unversioned token records, before versioned appends were introduced, and retains them on versioned token records. This documents existing observations without changing any record shape, writer, version, or retained bytes. Readers may encounter `cost_approximate` and `cost_unknown`. The writer emits `cost_approximate: true` when it uses fallback pricing and additionally emits `cost_unknown: true` when no price family is known and the last-resort price is used. Absent flags mean not flagged, not proof of an exact price. `cost_micro` remains the recorded estimate. Subscription rows do not carry these fields.
- The proxy writes Claude quota observations as `kind: "subscription"` for the primary and `kind: "subscription_backup"` for the backup. Both use `schema_version: 1`, UTC ISO `observed_at`, `http_status` and at least one utilization window. New rows carry `seven_day`, and historical rows can carry `five_hour`. Each window has `used_percentage` (0–100) and `resets_at` (Unix seconds). Optional fields are boolean `overage_in_use` and `limit_status` (`allowed`, `allowed_warning` or `rejected`).
- Token interruptions can add `kind: "partial_usage"`, `schema_version: 1`, written only when the proxy opts in. Required: offset-bearing `ts`, `api_id` (string or null), the container attribution fields `group`, `tier`, `session`, `task_id` and `message_id` (the last two can be null), and at least one nonnegative safe-integer counter among `in`, `out`, `cache_r`, `cache_c_5m`, `cache_c_1h`. Optional: `model` and the other counters. An absent `model` means unknown: no safe model identifier was observed, and readers must not substitute a default or price it. Absent counters mean unobserved, not zero. It has no price, flags or `cost_micro` and is not a completed call, spend, anomaly or quota. Unsupported versions supply no observation.
- NanoClaw's `src/subscription-limits.ts` replays backup observations for informational backup quota. Admin's `spend-aggregate.py` skips kinded rows except `partial_usage`. Admin's `subscription-usage.py` reads only `subscription` for quota. Both Admin readers ignore `subscription_backup`.
- Install and verify both compatible Admin readers (daily spend and subscription usage) before deploying or enabling the runtime writer that emits token schema 3. Both readers accept token schemas 0–3 so retained history stays readable. See Admin's `skills/daily-spend-rollup/references/usage-log.md` for the reader rollout.
- The main Admin mount `/workspace/proxy-logs/usage.jsonl` is read-only. Unsupported kinds and versions supply no invented observation.

## Expiration

- The owner may expire complete recognized records strictly older than 90 days and recognized records lacking a date. Token schemas 0, 1 and 3 use `ts`. Schema 2 is reader-compatible for historical task attribution but is reserved and not emitted by this writer. Owner retention preserves schema 2 rows rather than newly expiring them. Both schema 1 subscription kinds use `observed_at`; schema 1 `partial_usage` uses `ts`.
- Preserve records at the cutoff, unknown versions and partial frames. Preserve the bytes and order of all retained records.
