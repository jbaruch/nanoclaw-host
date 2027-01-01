---
name: nuke
description: Kill a running agent container on the deployment host by Telegram group JID. The orchestrator respawns a fresh container on the next message. Does NOT delete registration or group folder. Use when a container is stuck, hung, frozen, stale or needs a fresh start, or when asked to nuke, kill, stop or restart a group's agent.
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

The script lives in the main checkout at `nanoclaw/scripts/nuke-container.sh`. Replace `<chat-jid>` with the exact JID from Step 1. Run from that checkout root.

```bash
./scripts/nuke-container.sh '<chat-jid>'
```

Interpret the result by exit status, never by stdout:

- **Exit 0** — proceed to Step 3.
- **Nonzero** — report the failure and its diagnostic. Do not claim that no
  worker was running or that all were stopped, and do not retry. Finish here.

The [script's contract](https://github.com/jbaruch/nanoclaw/blob/a5f84ce217db3e00a4486aaf7103ae0fcffc67f8/scripts/nuke-container.sh#L7-L49)
defines JID validation, matching and exit behavior.

The group's registration, folder and `.checkpoints/` stay. To delete the
checkpoint pair as well, use the NanoClaw Admin `nuke_session` action with
`skipReentry: true`, under the Admin plugin's `rules/nuke-payload.md`. This
shell command has no such option.

## Step 3 — Report the result

Exit 0 means the script stopped the matching containers or found none at its
initial check; it does not say which, and nothing is checked after the stop.
Report exactly that:

```text
Stop command succeeded for <chat-jid>. Current container state not verified.
The next message starts a fresh container.
```

Do not infer the state from SQL, Docker listings or stdout, and do not run the
stop again without a new request. Finish here.
