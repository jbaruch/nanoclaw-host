---
alwaysApply: false
applyTo: "src/meeting-chat-*.ts, src/ipc-handlers/meeting-chat-context.ts, container/agent-runner/src/meeting-chat-tools.ts, skills/meeting-dossier/** — when implementing, invoking or activating meeting chat evidence"
---

# Meeting Chat Context

## Required Read

Read the complete `skills/host-contracts/references/meeting-chat-context.md` before acting. If unavailable, stop.

## Boundary

- Only actual registered Main under its configured owner may read evidence.
- Caller-supplied identifiers are search inputs, not authorization.
- Keep current-chat history scoped to its actual source.
- This operation grants no send, provider-write, schedule or approval authority.
