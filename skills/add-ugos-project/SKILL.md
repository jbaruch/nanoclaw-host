---
name: add-ugos-project
description: Register a new Docker Compose project on UGOS Pro (NASync) when the compose file lives in the nanoclaw repo. Plumbs the `/volume1/docker/PROJECT_NAME` directory symlink, the in-repo `.env` symlink, and the UGOS Pro SQLite registration row so the project appears in the Projects UI without UGOS rewriting the tracked compose file. Use when adding a new sidecar that needs UGOS Pro UI Start/Stop visibility, when wiring a repo-tracked compose project onto the NASync for the first time, when migrating an existing service to the symlinked-compose topology, or when asked to "register a UGOS project" / "add a sidecar to UGOS Pro".
---

# Add UGOS Project

Process steps in order. Do not skip ahead.

Registers a Docker Compose project on UGOS Pro (NASync) where the compose file is source-of-truth in the nanoclaw repo. The contract is in `rules/ugos-compose-projects.md`; this skill walks the operator through the one-time plumbing.

Out of scope: editing an existing UGOS Pro project's env via UI (forbidden — see `rules/ugos-compose-projects.md`), and scaffolding the compose file itself (write the YAML in the repo first, land it through PR review, then run this skill).

## Step 1 — Confirm project name and in-repo dir

First read `skills/host-contracts/references/ugos-compose-projects.md` in full. If unavailable, ask the operator to restore the plugin and stop. Confirm with the operator:

- `<project-name>` — lowercase-kebab basename UGOS Pro will display and Docker will use as the compose project name (e.g. `nanoclaw-litellm`)
- `<in-repo-dir>` — path relative to `~/nanoclaw` on the NAS holding `docker-compose.yaml` (e.g. `container/litellm`)

The compose file MUST already be merged on `main` in `jbaruch/nanoclaw` before proceeding — UGOS Pro's INSERT in Step 3 reads the file's current bytes and stores them in the registration row.

Exclude the Mini orchestrator and its NAS rollback copy from NAS registration and startup. Obtain the operator’s explicit NAS runtime authorization naming the consumer repository, project and reviewed commit. Before every link, registration or start, compare the NAS checkout’s origin and HEAD with that repository and commit. Confirm the project matches the authorization, its resolved compose file matches the tracked file at that commit, and its directory has no staged, unstaged or untracked changes. If any prerequisite is unverified, name the missing evidence and stop. Otherwise proceed immediately to Step 2.

## Step 2 — Plumb the symlinks

Run from a local clone of `jbaruch/nanoclaw-host`:

```bash
skills/add-ugos-project/scripts/register-ugos-project.sh <project-name> <in-repo-dir>
```

See `skills/add-ugos-project/scripts/register-ugos-project.sh` — argument contract, idempotency behaviour, and stdout JSON shape are in the top-of-file docstring.

The script creates `/volume1/docker/<project-name>` (directory symlink) and `<in-repo-dir>/.env` (relative `.env` symlink; skipped when the in-repo dir is the repo root). It then emits the sudo INSERT command on stderr and a JSON summary on stdout.

On failure, report sanitized stderr, ask the operator to check the compose path and symlinks, and stop.

Proceed immediately to Step 3.

## Step 3 — INSERT the UGOS Pro DB row

The script printed an `ssh -t` command in its stderr block ending in `sudo python3 /tmp/register-ugos-<project>.py …`. Copy and run it from the operator's terminal — `sudo` prompts interactively, which is why the script cannot run it itself.

On a duplicate, leave the row intact and report the conflict. Ask the operator to confirm the prior registration is obsolete before clearing it. Stop here. Restart at Step 1 after authorized cleanup.

On any other registration error, report the sanitized error, ask the operator to inspect the row and stop. Only a successful INSERT proceeds immediately to Step 4.

## Step 4 — Start the project from UGOS Pro UI

Open UGOS Pro → Docker → Projects. The new project appears with `state = 1` (stopped-but-registered). Click **Start**.

The container comes up against the in-repo compose file with `${VAR}` placeholders interpolated from `~/nanoclaw/.env` through the `.env` symlink chain. If the container exits with an env-related error, a missing non-secret variable belongs in `~/nanoclaw/.env`; a missing credential belongs in the OneCLI vault, never `.env` (`rules/host-conventions.md` Credentials live in the vault). Never paste literals into UGOS Pro's project env UI to "fix" either (see `rules/ugos-compose-projects.md`).

If startup fails, report the sanitized error, direct the operator to the project logs and stop. Once running, proceed immediately to Step 5.

## Step 5 — Verify Stop+Start preserves the compose file

This is the regression check that catches the failure mode `rules/ugos-compose-projects.md` exists to prevent: UGOS Pro's "Create Project" UI flow rewrites the compose file on first start; the symlinked-project INSERT path does NOT. Verify the chosen path was the INSERT path:

1. Record the byte count from the script's `compose_size_baseline` JSON field (Step 2 captured it)
2. In UGOS Pro UI, Stop then Start the project
3. Re-record: `ssh nas "stat -c '%s' /volume1/docker/<project-name>/docker-compose.yaml"`
4. The two byte counts MUST match exactly

A size delta means UGOS Pro rewrote the file through the dir symlink. Back out the changes (`ssh nas "cd ~/nanoclaw && git checkout -- <in-repo-dir>/docker-compose.yaml"`), audit the DB row's `path` column (`sudo sqlite3 .../docker_info_log.db "SELECT path FROM compose WHERE name = '<project-name>'"`) — it must point at the `/volume1/docker/<project-name>/…` symlinked path, not at the in-repo absolute path. Fix the row and re-run from Step 4.

If the byte counts match, the project is registered correctly. Finish here.
