---
alwaysApply: false
taskSnapshotContract: group-task-snapshot-v3
applyTo: "src/group-snapshots*, src/volume-mounts.ts, src/host-notice-ipc.ts, src/ipc-deps*, src/task-scheduler*, src/message-pipeline*, src/container-runner*, container/agent-runner/src/index.ts, container/agent-runner/src/format-task-row*, container/agent-runner/src/native-context-env*, container/agent-runner/src/run-script*, container/agent-runner/src/ipc-mcp-stdio.ts, container/agent-runner/src/task-cancel-result*, src/task-cancel-result*, src/ipc-handlers/tasks*, docs/task-cancellation-results.md, skills/** — when protecting projection mounts, selecting native floating scheduling or writing or consuming host group/task projections, accepted native dispatch metadata or terminal task-cancellation results, including reminder prechecks and watcher readers"
---

# Group IPC Snapshots

Before acting on this rule, read the complete contract at `skills/host-contracts/references/rules/group-ipc-snapshots.md` (relative to the installed NanoClaw Host package root unless already realized as a project path).
