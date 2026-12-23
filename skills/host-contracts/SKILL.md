---
name: host-contracts
description: >
  Resolve required NanoClaw host contracts, load operation constraints and identify
  exception checks before host work. Use for "deploy NanoClaw", "publish a plugin",
  "update image packages", "extract an overlay", "restore browser login", "enroll the private browser viewer", "relink
  WhatsApp", "recover a task", "check memory budgets", "read meeting chat evidence" or "capture Sessionize My Events"
  when a nanoclaw-host rule requires its full procedure. This skill reads the applicable policy;
  it does not deploy, operate services or grant approval.
user-invocable: false
---

# Host Contracts

Process steps in order. Do not skip ahead.

## Step 1 — Read the Applicable Contract

Read the exact reference named by the triggering rule before the affected
action. The rule cites the full path; use it verbatim and never search the two
`references/` locations for a matching filename. Both hold files with the same
name, so a bare `<rule-name>.md` is ambiguous. Resolve that path within this
installed plugin (ACR, the Agentic Context Registry that installs plugins), or
within this repository when maintaining it. A path rewritten by ACR is relative
to the consumer project. Missing or unreadable content stops the affected
action until the plugin is repaired.

For asynchronous worker admission, ownership, recovery, browser persistence, native agent validation or relay CI, read the full
[browser profile contract](references/browser-profile-storage.md).

For private viewer enrollment or access, read the full reference required by
`rules/browser-tailnet-viewer.md`:

```text
skills/host-contracts/references/browser-tailnet-viewer.md
```

For main-only meeting chat evidence, read the complete reference required by
`rules/meeting-chat-context.md`:

```text
skills/host-contracts/references/meeting-chat-context.md
```

For read-only Sessionize rendered capture and its consumer lookup, read the full
reference required by `rules/sessionize-rendered-capture.md`:

```text
skills/host-contracts/references/sessionize-rendered-capture.md
```

This read grants no runtime authority, approval or exemption. Resume the
original task under the loaded contracts. Finish here.
