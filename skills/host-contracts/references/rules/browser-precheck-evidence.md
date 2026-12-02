---
alwaysApply: false
applyTo: "** — when implementing, operating or retiring a reader of NanoClaw browser-precheck-evidence events, or retiring their producer"
---

# Browser Precheck Evidence

## Retirement

Keep the producer while a deployed reader still depends on it. The Mini Watcher
replacement reports Chrome recovery from its own native events. Before removing
the producer, verify that replacement on Mini and confirm there are no remaining
deployed readers. The legacy schema below applies where the old reader is still
installed. Do not add a new dependency on the legacy event.

## Producer and retention

NanoClaw owns the per-spawn container logs under
`containers/<group>/<session>/<spawn>.log` in the host log root.
The [producer contract](https://github.com/jbaruch/nanoclaw/blob/0696a1bca184a0b2227e7902535487506bee47e0/docs/browser-precheck-evidence.md)
names the schema of record, writer and retention implementation.
Main emits the event on stderr. The orchestrator persists it best-effort.
NanoClaw prunes whole files after seven days by modification time.

## Reader contract

The Mini Watcher Chrome recovery report reads bounded excerpts without
changing them. Read only `[agent-runner] browser-precheck-evidence` events,
with or without the orchestrator's `[ERR]` prefix. Version 1 requires
`schema_version:1` and exactly one payload: `generation`, a distinct
`before` and `after` pair, or `generations` with 1–16 fingerprints.
Fingerprints are lowercase 64-character hexadecimal strings. The runner
validates shape only. Optional `source` is the producer's source identifier. An absent source adds
no per-source count.
Unversioned marked records are unsupported legacy version 0. Unknown
versions or malformed marked records make correlation unavailable. Unmarked
lines are ignored.

## Interpretation

An absent event does not prove that a precheck did not run. A match does not
prove coverage and never authorizes restart, replay or website actions.
