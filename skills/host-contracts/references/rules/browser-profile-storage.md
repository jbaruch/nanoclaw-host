---
alwaysApply: false
applyTo: "** — when handling any browser task, including fare search, delegation, worker admission, ownership or recovery, or when implementing, operating or using authenticated browser persistence, changing or testing the dedicated browser, its agent validator or private CDP relay, or directing or using the rack Mini Screen Sharing handoff"
---

# Browser Profile Storage

## Required Read

- Before fare search or changing, testing or using the dedicated browser, its authenticated profile, agent validator or relay, read `skills/host-contracts/references/browser-profile-storage.md` in full.
- Its full text and named sections bind as rule content. Missing or unreadable content stops the affected action until the plugin is repaired.
- Read explicitly when triggered; never `@`-import the reference.

## Boundary

- Only the registered Main group whose folder equals the host-configured `MAIN_GROUP_FOLDER` (default `main`) may control the private browser bridge. The Host alone verifies this identity. Keep the plain private profile folder out of agent mounts, logs, every Git repository and all backups, including Time Machine. Never expose CDP, export credentials or clear authentication on routine deployment. Hand MFA to the operator.
- Until the verified worker cutover, scheduled Main keeps private CDP access to standing tabs. Except for voice clips covered by Main Slack voice-clip fetch, open notification links only through the Host page tool under the reference's Scheduled Main source read exception. The Host must enforce approved HTTPS origins and read-only paths before every navigation request, including redirects. No clicks, forms, scripts or sign-in.
- For an exact LinkedIn handoff, only the admitted Main Social cadence may read the canonical post and child under the binding reference's Exact LinkedIn handoffs in scheduled Social section. Keep all other notification reads under Source navigation.
- Narrow exception for the Work Inboxes Slack read. Applies when a scheduled Port Work Inboxes occurrence runs the reviewed Admin `slack-read.js` program in its standing Slack tab. Preconditions are binding: read `skills/host-contracts/references/browser-profile-storage.md` Work Inboxes Slack read before relying on it. Every other site script or site API call stays refused.
- Narrow exception for the Work Inboxes Navan Trips read. Applies when the dedicated Navan browser job admitted under the scheduled-task gate reads the Navan Trips list and itineraries. Preconditions are binding: read `skills/host-contracts/references/browser-profile-storage.md` Work Inboxes Navan Trips read before relying on it. It permits fixed read-only paths, switching trip views and pages as the only clicks, and an owner-account check by meaning. Stop and report when the page clearly is not Trips or the account is not the owner's. Every other Navan path and click stays refused.
- Narrow exception for anonymous fare search. Only registered Main may delegate an owner-requested search to the isolated fare service. Preconditions are binding: read `skills/host-contracts/references/browser-profile-storage.md` Anonymous fare search before relying on it. Every other browser task keeps its existing admission rules.
- Apply the Asynchronous browser workers section before delegation, worker admission, standing leases or recovery. At cutover Main delegates every browser task.
- Fetch a Slack voice clip's bytes only under the reference's Main Slack voice-clip fetch exception.
- Keep the native agent validator and main-only access checks on every consumer PR. Keep the Chromium smoke test until the reviewed Mini cutover.
- At cutover the consumer must validate the unmodified shipped config with `nginx -t` in the Compose-pinned nginx image. Prefer starting it unchanged. The binding reference permits only one strictly checked upstream change to synthetic loopback in a disposable test copy. In either case require real unprivileged, read-only startup in the same image and isolated HTTP discovery rewrite and WebSocket upgrade and echo checks.

## Rack Mini Operator Handoff

- Apply the Rack Mini Operator Handoff section of the binding reference when the owner uses native macOS Screen Sharing on the rack Mini.
- Require its current-state acceptance before directing an operator to that path.
- Every other deployment uses its existing approved device and identity path.
- Narrow exception for the Fifty macOS CI lane. One-use `mini-ci-macos` runners for the private `jbaruch/fifty-tabs-of-fares` repository's own branches may run under the existing macOS account. Read the reference's Fifty macOS CI Lane section before relying on it. Its workflow steps must never touch the profile, CDP or credentials.
