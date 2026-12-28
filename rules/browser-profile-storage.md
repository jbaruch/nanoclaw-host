---
alwaysApply: false
applyTo: "** — when handling any browser task, including fare search, delegation, worker admission, ownership or recovery, or when implementing, operating or using authenticated browser persistence, changing or testing the dedicated browser, its agent validator or private CDP relay, or directing or using the rack Mini Screen Sharing handoff"
---

# Browser Profile Storage

## Required Read

Read `skills/host-contracts/references/rules/browser-profile-storage.md` before acting. If unavailable, stop.

Only the registered Main group whose folder equals the host-configured `MAIN_GROUP_FOLDER` (default `main`) may control the private browser bridge. The Host alone verifies this identity. At worker cutover Main delegates every browser task. Only the Host may invoke the service under Anonymous fare search. Never expose CDP or export profile credentials. Stop the affected action if the full contract cannot be read.
