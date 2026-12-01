---
alwaysApply: true
---

# Agent File Permissions

Before acting on this rule, read the complete contract at `skills/host-contracts/references/rules/agent-file-permissions.md` (relative to the installed NanoClaw Host package root unless already realized as a project path).

Resolve the effective agent identity before writing agent state. Never substitute root or an assumed UID. Stop the affected action if the full contract cannot be read.
