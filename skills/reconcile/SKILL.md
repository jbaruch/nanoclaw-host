---
name: reconcile
description: Check NanoClaw plugin versions, content drift, pending drafts and workflow failures after promotion or manual edits, before releases or snapshots, or when a worker seems stale.
---

# Reconcile Plugins

Process steps in order. Do not skip ahead.

Run from the main NanoClaw checkout. The script reports repository, registry and installed versions, content checks, staging and workflow status.

## Step 1 — Run the reconcile script

```bash
./scripts/reconcile-tiles.sh
```

On exit `0`, report the scan and any pending work, then finish here. On abort or unexpected exit, report the sanitized diagnostic, ask the operator to check deployment access and stop. On a completed scan with exit `1`, proceed immediately to Step 2.

## Step 2 — Resolve reported issues

- **MISMATCH** — Keep the installation and report the printed versions as unresolved. Ask the operator to verify the release and installation logs before repair.
- **HASH-DRIFT** — Use the approved container refresh only with deployment authority and a verified registry build. Otherwise keep the installation and ask the operator to verify that build.
- **Lookup or hash check failure** — Leave the plugin untouched. Report the sanitized diagnostic and ask the operator to check access and rerun the scan.
- **Failed workflow** — Inspect the failed run and report the failing step and remedy.

A failed lookup blocks every repair for that plugin. Keep pending drafts. Report unknown results and failed repairs as unresolved with the next operator action. If a repair succeeded, proceed immediately to Step 3. Otherwise finish here.

## Step 3 — Verify repairs

```bash
./scripts/reconcile-tiles.sh
```

Report the result. For any remaining issue or abort, include the sanitized diagnostic and next action. Keep unresolved installations intact. Finish here.

## When to run

- After every promote cycle
- After manual plugin edits
- When container behavior seems stale or wrong
- Before creating a release or snapshot
