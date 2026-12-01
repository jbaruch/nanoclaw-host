---
alwaysApply: true
---

# Agent File Permissions

## Required Read

Read `skills/host-contracts/references/rules/agent-file-permissions.md` before acting. If unavailable, stop.

Resolve the effective agent identity before writing agent state. Never substitute root or an assumed UID. Stop the affected action if the full contract cannot be read.
