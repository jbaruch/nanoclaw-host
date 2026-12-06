---
name: nuke
description: Kill a running agent container on the deployment host by Telegram group JID. The orchestrator respawns a fresh container on the next message. Does NOT delete registration or group folder. Use when a container is stuck, stale, or needs a fresh start.
---

# Nuke Container

Process steps in order. Do not skip ahead.

## Step 1 — Identify the requested group

Use the exact Telegram chat JID supplied for the authorized stop or already
known from authorized context for that same group. If the JID is unknown or
ambiguous, ask for the exact JID and finish here. Do not guess from a group
name or query the deployment database directly.

Before operating the host, verify the NanoClaw checkout and deployment target
under [Host Agent Conventions](../../rules/host-conventions.md). If verification
fails, report why and finish here. Otherwise proceed to Step 2.

## Step 2 — Stop the group container

Run the private NanoClaw checkout’s `scripts/nuke-container.sh` from that checkout root. The script is supplied by that checkout, not this skill package. Replace `<chat-jid>` with the exact JID from Step 1.

```bash
./scripts/nuke-container.sh '<chat-jid>'
```

The [owning NanoClaw invocation and result contract](https://github.com/jbaruch/nanoclaw/blob/a5f84ce217db3e00a4486aaf7103ae0fcffc67f8/scripts/nuke-container.sh#L7-L49)
defines JID validation, matching and exit behavior.

### What the Host shell nuke preserves

The shell script only stops the running containers for the requested group. It
preserves the group's registration in `messages.db`, its folder and contents,
and its `.checkpoints/` directory. The orchestrator starts a fresh container on
the next inbound message. No manual restart is needed.

This shell command has no `skipReentry` option. The separate NanoClaw Admin
`nuke_session` IPC contract preserves checkpoints by default and allows explicit
deletion of the checkpoint pair with `skipReentry: true`. See the Admin plugin's
`rules/nuke-payload.md` for when that option applies.

Use the exit status, not stdout, to interpret the result. On nonzero exit,
report the failure and any available diagnostic. Do not claim that no worker
was running or that all workers were stopped. Do not retry the stop. Finish here.
On exit 0, proceed to Step 3.

## Step 3 — Report the verification limit

Exit 0 means the script either successfully stopped the matching containers
it found or found none running at its initial check. It does not distinguish
those outcomes by exit status or check Docker again after a stop. Report
that the command succeeded and that the group's current container state was
not independently verified. The Host shell workflow has no documented
machine-readable post-stop check for the exact JID. Do not infer current
state from raw SQL, Docker listings, or script stdout.

A new inbound message can start another container. Do not run the stop again
without a new request. Finish here.
