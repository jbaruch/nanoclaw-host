---
name: onecli-web
description: Open the Mac mini's OneCLI dashboard for the owner and close it afterwards. OneCLI runs in the Mini's Lima VM and publishes its web (10254) and the API its login calls (10256) inside the VM only, so http://localhost:10254 opens neither on the laptop nor on the Mini, and with the web port alone the sign-in fails with "Failed to fetch". Use before asking the owner to sign in to OneCLI or to do anything in its web UI, such as importing a key or a service-account JSON, connecting an app, attaching a connection or a secret to an agent, or approving a request.
---

# OneCLI Web

Process steps in order. Do not skip ahead.

The owner does the OneCLI web work themselves. This skill gives them a working
page, then takes the access away again. Never type the owner's password, keys
or tokens into OneCLI for them.

## Step 1 — Open both ports

Run, from this skill's directory, on the machine whose browser the owner uses
(the laptop, or the Mini itself):

```bash
bash scripts/onecli-web.sh open
```

The script's header holds its contract and overrides. It checks both ports
before changing anything, forwards `127.0.0.1:10254` and `127.0.0.1:10256` to
OneCLI in the Mini's VM (from elsewhere, over ssh alias `mini`), and checks
that the web and the login's session endpoint answer. Its stdout is one JSON
object whose `url` is the page to give the owner.

The ports are fixed: the web is built with `http://localhost:10254` as its
address and `http://localhost:10256` as its API, and the API allows only that
origin.

If it exits non-zero, show the owner its stderr, run Step 4 (close) to remove
whatever of this script's forwards a failed rollback left, report what close
printed, and stop. A port held by another process is the owner's to free.

Otherwise proceed immediately to Step 2.

## Step 2 — Hand the owner the exact page

Give the owner the printed `url` plus the path of the exact page and the button
they need, not "open OneCLI". They sign in there themselves. Wait for them to
say they are done.

Proceed immediately to Step 3.

## Step 3 — Verify the result

Read the result back from OneCLI: the connection, secret or grant exists, and
a real request through the gateway succeeds where that applies. Record what
failed, if anything.

Proceed immediately to Step 4, whatever Step 3 found.

## Step 4 — Close

Run, on the same machine as Step 1:

```bash
bash scripts/onecli-web.sh close
```

It removes only this skill's forwards, here and on the Mini. Then report
Step 3's result. If Step 3 failed, the owner retries from Step 1.
