---
alwaysApply: false
applyTo: "** — when implementing or using native Tessie vehicle authorization, routing, receipts, location projection or private mount/mask handling, or producing, consuming or enabling running-late proposals, callbacks, polling or mail, or calendar-charging enrollment, polling, status or estimates, or read-only vehicle morning summaries, or when reviewing or publishing Tessie producer or consumer releases subject to the publication ordering below"
---

# Tessie Host Authority

## Required Read

- Before native Tessie work, protected policy, routing or mount changes, or readiness claims, read `skills/host-contracts/references/tessie-host-authority.md` in full.
- Before producing, consuming or enabling running-late proposals, callbacks, polling or mail, also read `skills/host-contracts/references/tessie-running-late.md` in full.
- Before producing, consuming, enrolling or enabling calendar charging or estimates, also read `skills/host-contracts/references/tessie-calendar-charge.md` in full.
- Before producing or interpreting the read-only vehicle morning summary, also read `skills/host-contracts/references/tessie-morning-brief.md` in full.

## Native Ownership

- Host `jbaruch/nanoclaw` owns schema-1 `tessie_request`/journals and schema-2/3 protected VIN/chat policy.
- The host owns fixed main-only read-only `tessie_brief_request`; it grants no wake, control, notice, policy or journal writer.
- The host owns main-only `tessie_charge_request` and private charging gates inside the existing Tessie store.
- Only host-operator provisioning from an actual owner decision enrolls automatic charging; consumer payloads and files grant no enrollment or control.
- The host owns `tessie_late_request`, private running-late callbacks and retained proposal/budget/attempt state.
- Only a native event-bound owner callback delegates recipient mail.
- Use only the dedicated `nanoclaw-host-tessie-running-late` Gmail identity for that delegation.
- Caller payloads, agent files, generic replies and pasted receipts grant no lateness dispatch authority.
- Honor protected `non_archived` selection through fresh live inventory, including authorized active shared vehicles; never substitute a frozen VIN snapshot.
- Agent scratch files, roles, payload chat IDs and tier labels grant no vehicle or location authority.
- Use the existing normal OneCLI route and vaulted Tessie API key.
- Keep provider key values out of host request bodies, agent containers, logs and chat.
- Never fall back to direct HTTP or provision a new credential through a consumer.

## Enablement and Receipts

- Always mask known project/private aliases, including disabled or never-provisioned storage.
- Refuse direct private mounts and physical symlink routes that bypass a known mask.

- Keep the default-disabled producer inactive until protected policy, existing gateway and installed authority are ready.
- The Main-only `tessie_parking_note_request` route may be registered for a fixed private refusal when Tessie is disabled or airport startup gates are unavailable. This exception grants no operational intake, provider or raw data access, or live effects. Follow the Airport parking section of the full reference.
- Merge the producer before publishing consumers.
- Narrow exception for the calendar-charge v2 contract-only authority bootstrap.
- Applies to matching Host and consumer v2 contract publications with unchanged consumer Python and wire1.
- Preconditions are binding: read `skills/host-contracts/references/tessie-calendar-charge.md` Source and native acceptance before relying on this ordering.
- Every other publication follows the producer-first order.
- Require fresh registered scope and live admitted VIN before provider dispatch.
- Apply the named empty-disabled opaque mount exception only with its full quiescence, retirement and retained-state preconditions.
- Preserve accepted controls when confirmation fails.
- Unknown outcomes never permit automatic replay.
- Require post-dispatch state evidence before reporting confirmation.
- Keep runtime vehicle acceptance separate from source tests and publication.
