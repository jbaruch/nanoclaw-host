---
alwaysApply: false
applyTo: "src/db-task-occurrences.ts, src/inflight*.ts, src/task-scheduler.ts, src/state-migrations/**, skills/heartbeat/scripts/heartbeat-precheck.py, skills/heartbeat/scripts/heartbeat-checks.py, skills/system-audit/scripts/system-audit.py, skills/check-calendar/scripts/check-calendar-precheck.py, skills/check-calendar/scripts/remove-scheduled-reminder.py, skills/social/scripts/social.py, skills/silent-success-watchdog/scripts/audit-snapshot.py — when writing, migrating or reading the task_occurrences run ledger or reading task_run_logs"
---

# Run Ledger Contract

## Required Read

For `task_occurrences`, read the complete `skills/host-contracts/references/run-ledger-contract.md` before acting.
For legacy `task_run_logs` reads, read `skills/host-contracts/references/rules/task-run-log-reader.md` before acting.
Both references bind when a change touches both tables. Stop the affected action if its reference is unavailable.

## Boundary

- The host scheduler owns writes and migrations. Container readers remain read-only.
- Unsupported or unreadable state supplies no success or recovery proof.
