---
name: nuke
description: Kill a running agent container on the deployment host by Telegram group JID. The orchestrator respawns a fresh container on the next message. Does NOT delete registration or group folder. Use when a container is stuck, stale, or needs a fresh start.
---

# Nuke Container

Process steps in order. Do not skip ahead.

## Step 1 — Identify the requested group

Before operating the host, verify the NanoClaw checkout and deployment target
under [Host Agent Conventions](../../rules/host-conventions.md). From that
checkout root in Bash, query the same deployment database the nuke script uses.

```bash
COMMON_LOAD_ENV=0 source ./scripts/common.sh &&
  deploy_host "sqlite3 -readonly $(shq "$DEPLOY_PROJECT_DIR/store/messages.db") 'SELECT jid, name, folder FROM registered_groups;'"
```

Match exactly one registered group to the requested name or exact JID. Keep
its JID for Step 2 and its folder for Step 3. If the query fails, stop and report
the error. If there are no matches or several plausible matches, stop and ask
for the exact JID.

Once you have one verified JID, continue to Step 2.

## Step 2 — Stop the group container

Run the private NanoClaw checkout’s `scripts/nuke-container.sh` from that checkout root. The script is supplied by that checkout, not this skill package.

```bash
./scripts/nuke-container.sh '<chat-jid>'
```

The [owning NanoClaw invocation and result contract](https://github.com/jbaruch/nanoclaw/blob/a5f84ce217db3e00a4486aaf7103ae0fcffc67f8/scripts/nuke-container.sh#L7-L49)
defines JID validation, matching and exit behavior.

### What the Host shell nuke preserves

The shell script only stops the running containers for the verified group. It
preserves the group's registration in `messages.db`, its folder and contents,
and its `.checkpoints/` directory. The orchestrator starts a fresh container on
the next inbound message. No manual restart is needed.

This shell command has no `skipReentry` option. The separate NanoClaw Admin
`nuke_session` IPC contract preserves checkpoints by default and allows explicit
deletion of the checkpoint pair with `skipReentry: true`. See the Admin plugin's
`rules/nuke-payload.md` for when that option applies.

The script returns 0 if the stop succeeded or no matching container was
running. On any nonzero exit, report the diagnostic and stop. Do not parse
stdout. On exit 0, continue to Step 3.

## Step 3 — Verify the group is stopped

From the same checkout root in Bash, run this read-only check on the same
deployment host.

```bash
COMMON_LOAD_ENV=0 source ./scripts/common.sh &&
  deploy_host "docker ps --format '{{.ID}} {{.Names}}'"
```

Use the group-folder match in the owning contract to check whether a
container for the verified group is running. If none is
running, report the group stopped. If one is present or the check fails,
report that the group is not confirmed stopped. A new message can start
another container. Do not kill it without a new request.

Finish here.
