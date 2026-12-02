---
name: nuke
description: Kill a running agent container on the deployment host by Telegram group JID. The orchestrator respawns a fresh container on the next message. Does NOT delete registration or group folder. Use when a container is stuck, stale, or needs a fresh start.
---

# Nuke Container

## Step 1 — Identify the requested group

If the user provides a group name, run this read-only query in the deployment checkout verified under [Host Agent Conventions](../../rules/host-conventions.md).

```bash
sqlite3 -readonly store/messages.db 'SELECT jid, name FROM registered_groups;'
```

Match exactly one registered group to the request and verify its JID before
continuing. If the query fails, stop and report the error. If there are no
matches or several plausible matches, stop and ask for the exact JID.

## Step 2 — Stop the group container and verify

Run the private NanoClaw checkout’s `scripts/nuke-container.sh` from that checkout root. The script is supplied by that checkout, not this skill package.

```bash
./scripts/nuke-container.sh <chat-jid>
```

The script:
1. Looks up the group folder from the database by JID
2. Converts the folder name to the container naming convention (underscores → hyphens)
3. Finds and kills the matching container on the deployment host

### What nuke does NOT do

- Does NOT delete the group registration from the database
- Does NOT delete the group folder or its contents
- Does NOT unregister the group

Check the script result. If it failed, report the diagnostic and do not
claim the container stopped. If it reports no running container, report
that directly. If it reports killed container IDs, run
`docker ps --format '{{.ID}} {{.Names}}'` on the same deployment host
and verify the reported IDs are absent. If the check fails or an ID remains,
report that the stop is unconfirmed. The next message may start a fresh
container with a different ID.

Finish here.
