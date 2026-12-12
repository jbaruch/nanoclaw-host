# Browser Profile Storage

## Scope

- `jbaruch/nanoclaw` may persist website cookies, session storage and saved website passwords in its dedicated browser. On the rack Mini, native signed-in Chrome runs on macOS and `visible-browser` is its private nginx relay.
- Reuse approved website access autonomously across turns and restarts.
- API credentials remain in OneCLI.
- Website access grants no authority for unrelated actions on that website.

## Storage preconditions

- On a legacy containerized deployment, keep the profile in the plain private folder `~/.local/state/nanoclaw-browser/profile`, mode 0700, outside the project tree. On the Mini, keep the dedicated Chrome user-data directory local to the operator account, mode 0700 and outside every checkout.
- Mount a containerized profile only into the dedicated non-agent browser service. Keep the rack Mini profile on macOS and outside all container mounts.
- Never mount it into an agent container or copy it into the project, a group folder, an image or a log.

## Access and retention

- Only the literal main-tier agent may control browser sessions through the private CDP bridge.
- Private operator viewing uses the existing approved device/identity path.
- Never expose CDP or enable Funnel.
- Browser autofill may reuse saved website credentials for an approved account and matching origin.
- Agents must not reveal, export or log passwords, cookies or storage tokens.
- CAPTCHA solving is operator-approved.
- MFA requires operator handoff.
- Retain approved sessions and saved passwords until the operator removes them or the website expires or revokes them.
- Never clear authentication on a recurring schedule or routine deployment.

## Scheduled Main Work Inboxes Trips read

This section defines a contract for a future NanoClaw producer. It does not
enable the route or change browser permissions. Until the producer is deployed
and verified, the scheduled route remains unavailable.

- Only the NanoClaw Host may issue the scoped grant. At dispatch, bind it to
  registered literal Main, the exact running Work Inboxes occurrence and attempt
  from the Host ledger, the matching installed Admin consumer, its verified
  standing Gmail target, and the live worker identity. Use the scheduler's
  exact Work Inboxes task ID and `scheduled_for`, and require the current running
  attempt. Recheck ownership on each operation. A different Main task, a
  replacement worker or a caller presenting a copied receipt cannot use the
  grant. A prompt, Gmail receipt, target ID, or browser availability
  alone is not authority.
- Allow one isolated task-owned open at the fixed `https://app.navan.com/`
  entry point for the approved signed-in account's rendered Navan Trips list
  and booking detail reads. Do not accept a caller-supplied URL, follow links
  from mail, use site scripts or direct site API calls, or accept changes or
  book travel. Keep the general interactive open, hold and close grant out of
  the scheduled worker. If the Host cannot enforce the narrower scope, refuse.
- Atomically persist the one open claim against `(task_id, scheduled_for)`
  before browser dispatch. Concurrent requests for the occurrence share this limit.
  A new attempt, restart, timeout, missing result, or new request ID must not
  permit another open. Return the exact task-owned target in a private receipt.
  Verify ownership of that exact target in the pinned session before reading
  and again before closing. Never adopt or replace a tab by URL. Persist the
  close claim before sending it so a timeout or restart cannot replay it.
- Record the rendered read and cleanup outcomes separately. A refused or
  uncertain open, wrong account, or partial or uncertain read leaves Trips
  incomplete even if the target closes. A verified complete read, including
  one with no changes, remains verified if the close result is lost. Record
  cleanup as unverified until the Host verifies the receipt-bound target is
  gone in the pinned session. A missing session or close timeout proves
  nothing about target removal. Never reopen Trips or resend an uncertain close.
- Disposition each Navan email immediately through the normal Gmail flow.
  Finish the Inbox or Sent receipt and advance Gmail coverage independently
  of Trips. Settle any legacy staged Navan receipt on the next pass through
  the normal Gmail flow.
- Work Inboxes owns a documented, durable, versioned Trips queue. Each Navan
  email enqueues a check, deduplicated by trip or booking identity when known
  and by Gmail thread otherwise. Attempt queued checks only after the Gmail
  check finishes and only when the scoped task-tab route is available in that
  run. When the route is unavailable, retain entries for a later pass without
  emitting error cards or affecting Gmail progress.
- Record failures per queue entry. Retry an incomplete check on a later
  eligible pass only when the previous attempt's cleanup is verified. An
  entry whose cleanup is unverified is never retried: hold it and report it
  for Host cleanup. Retries stay within the Host's occurrence and claim limits. Isolate
  each entry's failure from other entries and from Gmail outcomes. Treat mail
  and queue entries as leads. Accept booking evidence only from a verified
  complete rendered Trips read. Verify the original exact Gmail binding before
  any return to that target.

### Durable state and receipt

Core owns the `trips-<occurrence digest>-<stage>.json` records in the
existing Host-only `browser-tab-state` volume
(`/var/lib/nanoclaw-browser-tabs`), outside agent mounts. The shared
occurrence ledger proves which attempt is running, not whether a browser
operation may be replayed. The occurrence digest is SHA-256 of the JSON array
`["occurrence", task_id, scheduled_for]`, using the exact ledger values.
Every stage is a JSON object with exactly three required keys, no extra
stage payload and no field defaults. `schema_version` is the integer `2`,
`stage` is the string `open`, `pin`, `read`, `close`, or `cleanup` matching
the filename, and `binding` is a 64-character lowercase hex string. The
following digest inputs are encoded as compact UTF-8 JSON arrays of strings:

- For a tab, hash `["tab", sessionId, targetId]` with SHA-256. Both IDs are
  the exact verified native values.
- For `open`, hash `["admission", groupFolder, attempt, startedAt, workerId,
  gmailTabDigest]`. `attempt` is the decimal string of the positive attempt
  number. `startedAt` is the exact admitted ledger timestamp. This stage
  spends the occurrence's open claim.
- For `pin`, `read`, `close`, and `cleanup`, use the verified Trips tab
  digest, not the Gmail tab digest. Those stages respectively pin the exact
  target, record complete coverage, spend the close claim, and record
  verified target absence.

An absent claim stage is unspent. An absent `read` means incomplete and an
absent `cleanup` means unverified. Only Core reads and writes the store.
Publish each stage atomically without replacing an existing stage, and
persist the open and close claims before dispatch. Unknown dispatch stays
claimed. A later attempt cannot reset claims or inherit access. Refuse
dispatch on invalid, unreadable, inconsistent, or unsupported state rather
than treating it as absent. The previous version 1 occurrence-ledger design was never activated.
Do not import unverified state from that draft or change the independent
version 1 consumer receipt. If prior-version claim state is found, refuse
activation until the Core owner accounts for its consumed claims. For future
versions, Core alone migrates recognized older records before dispatch,
preserving all occurrence keys and spent claims. Unsuccessful migration
keeps dispatch unavailable. Neither a retry nor a consumer may clear or
recreate claims.

The private version 1 receipt identifies the exact occurrence, admitted
attempt, pinned Trips binding when known, and the separate outcomes. Read is
`incomplete` or `complete`. Cleanup is `unverified` or `verified`. Only the
admitted Admin Inbox or Sent consumer may read it, through the Host's scoped
route. It must reject missing or unsupported versions and mismatched
bindings without accepting Trips evidence. A receipt is evidence, not authority
to open or close a tab. Do not put it in chat or shared agent state.

### Producer and rollout verification

NanoClaw Core owns the scheduler admission, scoped browser operation, durable
claim and private receipt. Admin Work Inboxes owns the Inbox and Sent consumer
and its coverage state. Publishing or installing this Host contract is not
evidence that either runtime implements it.

Before enabling the route, verify the published Host contract, deployed Core
and agent-runner revisions, and installed Admin consumer together through the
ordinary rollout. Pair offline success and refusal tests for the occurrence,
attempt, worker, consumer, Gmail binding and destination with receipt and
no-replay tests after competing claims, restart or an unknown outcome. For
both Inbox and Sent, exercise reminder and booking-bearing mail, deduplication,
legacy staged receipt recovery, and an unavailable task-tab route. Verify that
Gmail finishes and advances coverage before any Trips attempt and that an
unavailable route leaves queued entries intact without error cards. Exercise
a complete no-change read followed by a lost close result, a partial read
followed by verified cleanup, and a replaced Gmail target. Verify the separate
read and cleanup outcomes, per-entry failure isolation and later retries,
preserved Gmail outcomes, and absence of any repeated open or close.
Confirm interactive tools remain unavailable to scheduled workers under this
scope. On a naturally due authorized Main occurrence, verify the exact private
target, the rendered Trips result, and the original Gmail binding before
returning to that target. Record versions and outcomes without credentials or
page contents. Do not force a run or widen access to obtain rollout evidence.
Missing or failed verification leaves the route unavailable.

## Rack Mini Operator Handoff

This approval applies to the operator-owned rack Mac mini hosting
`jbaruch/nanoclaw` in its Lima VM. The owner operates the existing
macOS account and NanoClaw's dedicated Chrome profile on the Mac.

1. Use the Mini's built-in macOS Screen Sharing server over the operator's
   existing private Tailnet. Connect directly from an existing approved device
   under the owner's control. The owner may use the macOS client or a client on
   an approved iPhone that supports direct authentication to the native server
   with the same macOS account. Choose a Standard session when the macOS client
   offers a session type. A client that needs a separate VNC password or a
   remote-access relay is ineligible.
2. The Mac account and device checks both apply. Use macOS account
   authentication with Screen Sharing restricted to the existing account.
   Leave the shared VNC password and unsolicited control requests disabled.
   Follow Storage Preconditions and Backup in this reference.
3. The handoff is for the human operator. Pass the site and the required step
   without account secrets. Pause browser control before the owner enters any
   credential, MFA code, passkey or payment details. The owner performs any
   irreversible confirmation only under its existing action approval. Resume
   on the owner's report and verify the visible account and requested result
   through the existing main-only bridge. Keep credential values, passkey
   dialogs, MFA material and payment details out of agent inputs and logs.
4. This approval supplies no agent or guest access to the Mac session, account,
   profile or Screen Sharing service. Keep CDP private under the existing
   bridge contract. Keep Screen Sharing off the public internet. Leave Funnel
   and general remote-access enrollment disabled.

### Current-State Acceptance

Verify the applicable published Host contract and deployed NanoClaw path. Use
current native configuration and the owner's approved devices as evidence.

- Bind the actual Mini and each selected source device to their native Tailnet
  identities. Verify the native Screen Sharing listener on TCP 5900. Read the
  complete effective ACL and grants for that port, including overlapping
  allows. Confirm only the selected devices can use this path. Confirm the
  service has no internet publication or router
  forwarding and that agent and guest networks have no path to it.
- Read the native Screen Sharing settings and evaluate effective account
  access, expanding groups. Confirm the existing owner is the only interactive
  account admitted. Verify the shared VNC password and unsolicited control
  requests are disabled. Confirm the approved device reaches the expected
  existing Chrome session through the Tailnet with
  macOS account authentication. An iPhone client needs its own observed pass
  before the handoff uses it.
- Observe one real operator takeover and follow-up verification. Verify that
  effective Tailnet access, publication settings, and guest/agent network
  policy exclude those paths. Verify that the browser profile and CDP exposure still
  meet their private boundaries. No source branch, fixture, endpoint label, or
  caller role can stand in for a live result.
- Record the published contract version, deployed commit, date, and acceptance
  outcomes. Keep native identities and addresses in private operator evidence.
  Keep credential input, browser contents and unredacted configuration out of
  shared evidence. Recheck after a change to the approved source device,
  Tailnet policy, macOS account or screen-sharing settings, or browser exposure.
  Pause the handoff when the current evidence is missing or any check fails.

Every other deployment uses its existing approved device and identity path.

## Backup

- Exclude the entire profile from every backup, including ordinary Time Machine, encrypted backups and group archives. Keep it out of every Git repository, including private ones.
- Verify the Time Machine exclusion on the Mini before relying on authenticated persistence. Keep the local path in private operator evidence.
- After profile loss the operator signs in again. Never back up or export credentials, cookies or session material for recovery.

## Native visible-browser lookup

- Host `jbaruch/nanoclaw` installs `container/visible-browser/validate-agent-cdp.mts` as `/usr/local/lib/nanoclaw/validate-visible-browser.mts` in the agent image.
- Invoke only `node /usr/local/lib/nanoclaw/validate-visible-browser.mts`; it takes no stdin or task-supplied endpoint.
- The host injects non-secret `VISIBLE_BROWSER_CDP_URL` only for main's private browser attachment; operators never set this capability variable in `.env`.
- Exit 0 emits only JSON `{"available":true}` and a newline; unavailable, substituted, malformed or headless results exit nonzero with empty stdout and an actionable redacted diagnostic.
- Preserve every access and retention constraint after this lookup; availability grants no owner identity or website action authority.
- Missing target or incompatible output requires repairing the installed image, never local-browser fallback or credential export.

## Browser CI

- On every consumer PR, retain the native agent validator checks in `src/visible-browser-guard.test.ts`, including fixed-endpoint discovery, success output and redacted refusal. Keep the main-only network and capability injection checks in `src/visible-browser.test.ts`.
- Until the reviewed Mini cutover, also build the dedicated Chromium image and run `container/visible-browser/smoke-test.sh`. Require sandboxed visible startup, private CDP isolation, noVNC health and synthetic profile persistence across restart.
- At cutover the consumer replaces the image smoke test with a deterministic relay test on every PR. First run `nginx -t` on the unmodified `container/visible-browser/nginx.conf` in the nginx image pinned by digest in `docker-compose.yml`. Require it to pass before any substitution.
- Run the test in an isolated disposable network. Prefer placing the synthetic endpoint at the configured upstream so nginx starts with the shipped config unchanged. If isolation requires loopback, change only the upstream endpoint of the expected `proxy_pass` directive in a test copy. Require exactly one active directive matching the full expected line, replace its endpoint once with the synthetic loopback endpoint, and fail if the production upstream address remains or any other byte differs.
- Start nginx with the selected config in the same pinned image under the service's unprivileged, read-only settings. Have the synthetic endpoint advertise Chrome’s local authority, `127.0.0.1:9222`, in its debugger URLs. Request `/json/version` through the relay and require HTTP 200. Every returned debugger URL, including `webSocketDebuggerUrl`, must name `visible-browser:9222` and preserve its path. This rewrite applies to the discovery response. The `proxy_pass` endpoint selects where nginx sends the request.
- Connect to the returned URL. Require a successful WebSocket upgrade (HTTP 101), send a known payload and verify the echoed frame. Fail CI on startup, rewrite, upgrade or round-trip failure. Config-string assertions alone cannot pass this gate.
- Use no signed-in profile, live browser, real CDP endpoint, host LAN or credentials in the relay test. Keep the real-device Screen Sharing acceptance separate.
