# Tessie host authority: policy 2/3, wire and command journal 1

Producer: `jbaruch/nanoclaw` `src/host-plugins/tessie/`. Consumer:
`jbaruch/nanoclaw-tesla` deterministic scripts. Default disabled
(`TESSIE_ENABLED=true` is required). This producer creates no OneCLI actor,
credential or grant and performs no provider operation on import or registration.

## Identity and protected policy

Native `tessie_request` uses `IpcHandlerContext.sourceGroup`, verified from the IPC
task directory. Resolve exactly one current registered JID for that folder,
rechecking after native I/O and before dispatch. Caller chat IDs and role fields
are never authority. Main IPC calls use the same protected role/VIN checks.

Host owner provisions `DATA_DIR/tessie-authority` at `0700`, owned by effective
host UID, and empty child `.agent-empty` at `0555`. Existing unsafe directories
block agent startup even when the feature is disabled or initialization fails.
`volume-mounts.ts` masks this directory in main's project view and additional
project aliases; direct additional mounts of private authority are refused.

`policy.json` is a regular single-link host-owned `0600` file, bounded to 1 MiB.
Reads use held, no-follow directory/file descriptors and validate identity and
metadata before/after reading. Linux leaf access stays beneath `/proc/self/fd`.
The same held directory anchors private command journals. No agent write API or
agent scratch fallback exists.

Protected `policy.json` version 2 has exactly `schema_version: 2`, `vehicle_selection`,
arrays `owner_chats`, `control_chats`, `read_chats`, `vehicles`, nullable
`default_vehicle`, and nullable integer `low_battery_percent` (1–100).
`vehicle_selection` is `explicit` or `non_archived`. Empty roles authorize nobody.
The host owner supplies actual existing chat identities during separately
owned setup. Agent scratch data never updates this policy.

In `explicit` mode, vehicles have exactly `vin`, normalized nonempty `alias`, and
boolean `shared`. VINs/aliases are unique; the default alias must be listed or
null. Live inventory must contain a selected listed VIN exactly once. Non-shared
entries require native `last_state.access_type === 'OWNER'` and
`is_active === true`. Protected `shared: true` explicitly permits that listed
vehicle's live account access.

In `non_archived` mode, protected `vehicles` must be empty and `default_vehicle`
null. This is the owner's explicit dynamic opt-in for every non-archived vehicle
in this Tessie account, including current or future shared vehicles. Each policy
projection, discovery, read or new control obtains fresh bounded `/vehicles`
inventory. Admit only unique valid VINs with actual `is_active === true` and
recognized native access `OWNER` or `DRIVER`; missing/null/unknown metadata never
grants access. Derived `shared` is false for OWNER and true for DRIVER. Newly
active/unarchived vehicles join without a policy edit; archived vehicles leave
before another provider operation. There is no snapshot writer, mirror or daemon.

Derive aliases from normalized nonempty native `last_state.display_name`, using
stable `Vehicle <VIN>` when absent. Duplicate names receive a VIN suffix that
fully disambiguates them; any remaining ambiguity refuses dispatch. Aliases are
presentation and confirmation inputs, never vehicle identity. A rename requires
the new exact `<alias>:<action>` confirmation; it cannot silently retarget a VIN.
Only admitted vehicles enter the schema-1 own-role client policy and inventory
projections. Normalize native nested access for that deterministic reader.

The compatible runtime reads protected policy versions 2 and 3. Version 3 adds
exactly `charge_automation`: null or the host-operator-provisioned configuration defined in
`tessie-calendar-charge.md`. Version 2 remains unchanged and grants no calendar
charging. Version 3 with null enrollment is likewise inactive. Publish and install
the dual reader before the host operator provisions a version-3 policy. No consumer migrates
or writes protected policy. An unsupported policy version
refuses with actionable `policy_version`; it is never silently accepted, migrated,
rewritten or treated as an empty/open policy. The host owner preserves the prior
file and provisions the reviewed version while the feature is disabled. Policy
version 1 was declared before the producer was enabled; no live writer cutover
or automatic migration is part of this source delivery. Deploy/install this
reader and authority before provisioning version 2 or enabling the consumer.

## Empty-disabled opaque mount exception

Known project views and resolvable project/private aliases always receive the
empty private-directory mask, even while Tessie is disabled or never provisioned.
Host spawn bootstrap may create only never-provisioned empty `0700` storage and
its owned, empty `0555` mask through held no-follow directories. Existing unsafe
storage refuses startup; bootstrap writes no policy or command authority.

A narrow exception preserves existing owner-approved host mounts whose paths are
opaque inside a Docker-out-of-Docker orchestrator. Preconditions (all required):

1. Tessie is disabled and the held private store contains only `.agent-empty`.
2. The mount passed the existing host-owner mount allowlist.
3. No other host authority requires resolving that mount; its stronger guard wins.
4. The host owner quiesces agent admission, retires every pre-provision agent
   including opaque-mount agents, and provisions policy/enables the authority
   before resuming admission. Existing containers cannot acquire masks later.

When Tessie is enabled or any private content is retained, refuse unresolvable
mounts with an actionable host-resolvable-path diagnostic. Later disablement does
not reopen mounts over retained policy, journals or unknown private entries.
Direct private mounts and canonical/physical symlink routes that bypass a known
mask remain refused. This exception grants no vehicle operation or policy writer.

## Existing OneCLI gateway

Use the existing owner-authorized normal `main` OneCLI route through `resolveOneCliRoute` and the
bounded no-redirect JSON helpers. The gateway injects the existing vaulted Tessie
key for exact `api.tessie.com`; no key value enters host request bodies, agent
containers, output, logs or chat. Existing OneCLI configuration is sufficient.
Missing gateway configuration refuses the request without direct HTTP fallback. The host's protected VIN/chat
checks apply before its provider requests.

## Wire schema

Task-file envelope uses native `requestId` (32 lowercase hex), native session name,
`type: 'tessie_request'`, and `payload`. `payload: 'policy'` returns only own-role
presentation and listed vehicles, excluding credential ID/other role JIDs.
Otherwise payload has exactly:

- `schema_version: 1`, `method: 'GET' | 'POST'`, fixed `path`;
- string-valued `query`, nullable JSON-object `body`;
- nullable `confirmation`, exact `<alias>:<action>` for controls.

`operations.ts` owns fixed routes, supported commands and parameter bounds. No
wake, uncached read, arbitrary query, header, URL or unsupported control exists.
Reads preserve provider cache defaults. Controls allow explicit Tessie attempts
1–3 and no host retry. Non-owner location/drivers requests are refused; every
other non-owner response uses a positive documented field projection. Unknown
fields are dropped on the host before IPC. Owner output still follows the
consumer's explicit location-disclosure rules.

Success has `schema_version: 1`, integer HTTP `status`, projected JSON `data`, and
for control receipts `dispatched_at_epoch` from the actual host dispatch boundary.
Errors have `schema_version: 1` and fixed safe `error: {code, message}`. Provider
error bodies, native credential metadata, paths, proxy configuration and headers
never enter this projection. Native atomic `writeScriptResult` publishes replies.

## Durability and confirmation

A fixed per-broker queue serializes authorizations and requests; pending work is
bounded to 32. Before a control POST, exclusively create and fsync a private
`command-<digest>.json` intent, then fsync its directory. Bind request ID to source
JID and complete normalized request (fixed field order and sorted query/body keys).
After durable intent I/O, recheck current registered identity and protected policy
immediately before POST. No POST occurs before intent durability.

The broker-owned `DATA_DIR/tessie-authority/command-<digest>.json` journals use
the Stateful Artifacts **Gate Store carve-out**: an existing uncertain intent
refuses a POST, while absence permits admitting a new intent. A reader meeting
an unsupported journal version refuses with the safe actionable `journal_version`
diagnostic: update the host reader for the retained schema, preserve the intent,
inspect cached vehicle state, and never delete the journal or replay the prior
command to recover. Only version 1 is currently accepted. If the owner later
accepts an older version, it must migrate and rewrite that older record on read.

The host owns journal schema 1. An intent has exactly integer `schema_version: 1`,
`binding` (lowercase SHA-256 of the source JID and complete normalized request),
and `outcome: 'uncertain'`. A completed record has exactly `schema_version: 1`,
the same `binding`, `outcome: 'complete'`, and `reply`. Its reply has exactly
`schema_version: 1`, integer HTTP `status` (100–599), `data`, and finite
nonnegative `dispatched_at_epoch`. A 2xx receipt's data has exactly boolean
`result`; every non-2xx receipt's data is null. The filename hashes source JID
and native request ID, independently of the request binding. Only version 1
completed records with all fields validated can be returned. Unsupported,
partial, malformed, mismatched or uncertain state is preserved and refused;
there is no implicit migration, guessed default, rewrite or fresh POST.

Completed identical native retries return their original receipt after current
policy/role and normalized request binding checks, before gateway/inventory I/O.
This is historical readback, including when a dynamic vehicle was later archived
or renamed; it never performs a new effect or admits a new intent. New controls
always require fresh live admission and current alias confirmation. No second
POST is sent. Different bindings, torn journals, timeouts and unknown outcomes never
replay automatically, including after restart. Keep private intent history until
the owner resolves uncertainty; no implicit pruning or manual erasure recovery.
Tessie `result: true` means acceptance only. The consumer requires matching state
with timestamp at or after host dispatch. Failed/stale readback preserves that
receipt as unconfirmed. No automatic resend follows uncertainty.

## Delivery and acceptance

Publish/install the matching `nanoclaw-host` authority before enabling consumers.
Merge this producer before publishing a reader. Keep broker disabled until native
VIN/chat policy is provisioned by the host owner. Deploy producer/consumer
through canonical host workflow, then separately verify installed bytes, real
role denial, cached sleeping-car reads, and one explicitly authorized reversible
control on a selected awake vehicle with post-dispatch readback. Verify actual
`tessie-watch` cadence registration before calling the recurring feature shipped.
This source change exercises synthetic fixtures only; Tesla issue #1 remains open
for runtime acceptance. Tesla2–6 follow the foundation; Tesla8 remains held. The separate Tesla7 running-late contract is `skills/host-contracts/references/tessie-running-late.md`; its proposals grant no vehicle control or location disclosure.

Regression owners: `src/host-plugins/tessie/*.test.ts`,
`src/container-runner.security.test.ts`, consumer `tests/test_native.py` and
accepted/confirmation regressions. No real vehicle, account, calendar or live
OneCLI policy operation is part of those fixtures.

## Calendar charging

Read `skills/host-contracts/references/tessie-calendar-charge.md` in full before
calendar charging, enrollment, polling or reusable energy estimates. It owns the
policy3/enrollment2 and home-bound schema-2 charge/notice gates in the same protected
Tessie store. Legacy nested enrollment1 remains basic-policy-readable but grants
no charging authority; legacy gate1 records remain typed holds, never absence.
The contract-only calendar-charge v2 bootstrap follows the publication order in
that reference; all other releases retain the producer-first order above. It adds no callback database migration, credential, role or agent-writable
authority. Existing manual Tessie requests and command-journal schema 1 retain
all their current checks. Source publication supplies no enrollment, installed
readiness, cadence or vehicle acceptance.

## Vehicle morning summary

Before producing or consuming the fixed read-only summary, read the complete
`skills/host-contracts/references/tessie-morning-brief.md`. It owns the bounded
owner-only cached history extension, per-condition evidence/privacy and optional
Admin gather projection. It introduces no wake/control/notice or persistent writer.

## Airport parking

Contract: tessie-airport-parking-host-v3

Airport parking is a separate default-disabled producer. Only the host
operator provisions `airport-enrollment.json` in the existing protected
Tessie directory. The file uses the same bounded, regular, owner-only
`0600` read contract as `policy.json`. Schema 1 has exactly two fields and
grants no climate. Schema 2 has the same two fields plus required
`climate_on_landing`, and may add only the two optional settings below.
Any other field holds the enrollment.

- `schema_version`: integer 1 or 2.
- `owner_chat`: the exact registered Main Telegram JID, also admitted as an
  owner by current protected Tessie policy.
- `climate_on_landing` (schema 2 only): boolean, the one explicit
  operator-provisioned climate grant. Only `true` grants.
- `climate_lead_minutes` (schema 2 only, optional): integer from 1 through 60.
  Missing uses 5. This is how many minutes before the airport-arrival drive
  block climate becomes due.
- `battery_reserve_percent` (schema 2 only, optional): integer from 0 through
  50. Missing uses 5. This is the battery-guard home reserve, in percent.

A present optional field with a non-integer, out-of-range, or otherwise wrong
type holds the enrollment with the same fixed diagnostic as any other
malformed file. Schema 1 rejects both fields. Neither field changes the
2-point climate allowance or the drain warning's own ten-percent reserve.

A missing enrollment leaves the producer disabled. A malformed file,
unsupported version, or changed owner holds it with a fixed diagnostic. The
producer has no enrollment writer. Generic `TESSIE_ENABLED`, an owner role by
itself, or travel state never enrolls it. This file does not select vehicles.
Each VIN still requires admission by the current vehicle policy and inventory,
including any dynamic `non_archived` selection.

Before binding operational airport note intake, registering any other airport
handler, or starting a poll, require `TESSIE_ENABLED=true`, that
enrollment, the matching installed Host contract, the installed Travel
`flight-assist-airport-parking-read-v1` contract, and the existing authorized
OneCLI routes. Revalidate the enrollment and owner before reads and after
awaited I/O, and revalidate owner and VIN admission after reserving a notice
and immediately before sending it. Revocation does not clear any parking
record or notice slot.

The host may register the single Main-only `tessie_parking_note_request` IPC
route before those gates pass. With Tessie disabled or any required airport
startup gate unavailable, no operational intake may be bound. For a valid
native Main request envelope, the route may only write the fixed private IPC
result with `schema_version: 1` and `error: {code: 'airport_parking_held', message}`,
where `message` is the fixed Host diagnostic, never derived from the request
payload or a gate failure. Preserve existing Main access checks and private
result-path checks. This exception authorizes no second route, provider or raw
data access, enrollment or parking-state reads or writes, polling, notices,
vehicle operations, or other live effects beyond the refusal receipt.

The producer can correlate owner flight evidence with the exact approved
calendar drive block and cached state for an admitted vehicle. It never wakes
or controls the vehicle, except the single grant-gated climate start below. Private observations and owner parking notes stay
in the protected store. An uncertain notice remains reserved and is not replayed.
This contract grants no enrollment, runtime activation or additional provider
access.

### Parking records and notice slots

The private Host airport producer alone reads and writes
`airport-<sha256([owner,trip])>.json` in the same protected directory. It
hashes the UTF-8 JSON array of owner JID and outbound numeric trip ID. It
writes only schema 3, reads schemas 2 and 3, and migrates schema 2 as
below. A schema 2 record has
exactly `schema_version`, `owner`, `trip`, `vin`, `airport`, `label`, `note`,
`homeKm`, `baseline` and `notices`. A schema 3 record has exactly those
fields plus `returnLeg`. Require a matching filename and owner,
positive integer trip and airport IDs, a valid admitted VIN, a nonempty
control-free label, and a null or control-free note of at most 300 characters.
`homeKm` is a finite distance from 0.001 through 2000 km.

- `baseline` has exactly `at` and `chargeAt` in epoch milliseconds, `battery`
  percent from 0 through 100, `range` in miles from 0 through 2000, and
  `latitude` and `longitude` in valid degree ranges.
- `notices` has exactly three booleans, `parked`, `drain`, and `return`.
  A true slot is consumed, not proof of delivery. Persist and sync the slot
  before sending. Never clear or replay it after an uncertain delivery.
- `returnLeg` (schema 3, required) is either the bound leg or `null`. The
  bound leg has exactly `flightId`, a positive safe integer ID from the
  validated owner flight index, and `scheduledArrivalMs`, that leg's
  scheduled arrival as a positive safe integer of UTC epoch milliseconds.
  Only the schema 2 migration writes `null`. A new record always carries a
  bound leg. Neither form changes after it is written.

Both the parking poll and the Main-only owner note operation validate the
record before use. Malformed, unreadable or unsupported records, and a
schema 3 record with a missing or invalid `returnLeg`, hold unchanged.
There is no deletion and no migration other than the schema 2 one below.

#### Binding the return leg

The return leg is chosen once, when the producer verifies the parking
correlation for an outbound trip with no record yet. Candidates are legs in
the validated owner flight index, from any Travel trip ID, that are the final
leg of their journey, arrive at the record's airport, and are scheduled to
arrive after the outbound flight's scheduled departure. Drop cancelled and
diverted candidates first, then bind the one with the earliest scheduled
arrival. Write the record with `returnLeg` and the verified parking
observation, and sync it, before any notice or climate step. With no
candidate, write nothing; a later poll may correlate again while the car is
still parked.

On later polls the bound leg is the index leg whose ID equals
`returnLeg.flightId` and whose scheduled arrival equals
`returnLeg.scheduledArrivalMs`. Delay and landing come from that leg's live
operational arrival and its matching drive block. Never re-select, rebind or
substitute another flight. A later flight into the same airport, even on the
same route, is not a rebooking.

If a validly read index no longer has the bound leg, or shows it cancelled or
diverted, or has the ID with another scheduled arrival, the record holds its
return-dependent work: no return notice and no climate on that poll. The
first such poll reserves the `return` slot under the slot rules above and
sends one fixed owner notice. It says the bound return flight no longer
matches, so no return reminder follows, and climate starts only if that same
flight lands. An unreadable or invalid index holds without a notice. The
parked and drain notices are unaffected.

One leg acts for at most one record per owner and VIN. When valid schema 3
records for the same owner and VIN bind the same `flightId` and
`scheduledArrivalMs`, exactly one acts: the latest `baseline.at`, and on
equal `baseline.at` the greater `trip`. The others hold.

#### Schema 2 records and rollout

A schema 2 record has no evidence of which return flight it belongs to, so
it is a retained, unbound hold. With v3 installed, the producer migrates a
valid schema 2 record on its first read, by poll or note operation, before
any other use. It rewrites and syncs the same file with `schema_version: 3`,
every other schema 2 field value unchanged, and `returnLeg: null`. It never selects or
backfills a leg. A record with `returnLeg: null` gets no notice and no
climate, keeps its note, notice slots and any climate gate, and never blocks
a new trip: new trips use their own filename, and owner-note selection never
picks it.

The note operation replaces only `note` on one record with a bound
`returnLeg` whose `parked` slot is consumed and whose `return` slot is not.
Without an explicit trip it selects among those records only. An explicit
trip naming a record with `returnLeg: null` holds unchanged.

Missing state allows a new record only after a verified correlation and a
bound return leg. Schema 3 writes require installed contract
`tessie-airport-parking-host-v3`. A producer that reads schema 3 holds all
airport work while v1 or v2 is installed. An older producer holds on the v3
marker and holds on schema 3 records as unsupported. Publication order:
merge and deploy the producer whose poll and owner-note readers accept both
schemas, with reviewed tests for both, then publish this contract. Publishing
it first only holds airport work until that producer is deployed.

### Climate on landing

Climate requires installed Host contract v3, a schema 2 enrollment with
`climate_on_landing: true`, and a parking record with a bound `returnLeg`.
Enrollment schema 1, `false`, a missing grant, or a schema 2 parking record
or one with `returnLeg: null` never starts climate.
Consumer payloads, travel state and owner role grant nothing. Revoking or
downgrading the grant stops further starts but clears no gate.

The private producer alone reads and writes `climate-<sha256([owner,trip])>.json`
schema 1 (same hash input, directory and `0600` contract as the parking record;
gates keep their original key and are never migrated). Exactly `schema_version`,
`owner`, `trip`, `vin` and `phase`, plus `notice` (the skip text, at most 400
characters) only on skip gates. `phase` is `skipped`, `attempted` or `refused`
(a skip whose notice was definitely refused; it always carries `notice`);
absence means no decision. Require matching filename and owner, a
VIN equal to the parking record's, and an existing valid parking record.
Malformed, unreadable or unsupported gates hold unchanged and are validated
before any provider read or send. Never clear, prune or migrate a gate.

A start is considered only when all hold: the record's bound return leg
matches under Binding the return leg, is not cancelled or diverted, and has
computed status `landed`; the parking record's vehicle is
admitted and still parked within 150 m of the baseline; and exactly one Travel
`airport_arrival` drive block exists for the bound leg's canonical leg key
whose vehicle selector is null or matches the VIN or alias. That block's start
is the actual arrival plus Travel's post-arrival delay, so climate is due from
`climate_lead_minutes` (default five) before block start until block end;
outside that window nothing happens. A delay re-plan needs no state: each poll re-reads flight and block,
so a moved block moves the due time until a gate is written. A bound leg not
yet landed starts nothing; a cancelled, diverted or missing one holds under
Binding the return leg.

Battery guard, from the same cached charge projection as the drain warning
extrapolated to now: when projected charge minus a 2-point climate allowance
is below the percent needed to drive home plus `battery_reserve_percent`
(default 5; or, when that percent is unknown, the cached range cannot cover
`homeKm` or charge is under that same reserve), write `phase: skipped` and
then reserve and send one owner notice
(the `skipped` gate is written and synced before sending, so an unknown send
outcome is never resent). If the transport definitely refused the notice before
any send, the gate becomes `refused` and the next poll rewrites it to `skipped`
before sending the stored `notice` once more; a second refusal or any unknown
outcome is final. No climate starts.

Otherwise write `phase: attempted` and sync it BEFORE dispatch, then send
through the existing serialized broker `execute` path as the owner, with the
fixed `POST /<vin>/command/start_climate` request, its standard confirmation
`<alias>:start_climate`, and a request ID derived from the gate name, so the
command journal also refuses a second attempt. Never add a route. At most one
start per trip: any error, refusal or unknown POST outcome stays `attempted`,
is never replayed and needs host inspection. Success writes nothing further.

Revalidate the enrollment grant, installed v3 contract, owner and identity
before reads and after every awaited I/O; revalidate vehicle admission after
the guard decision and immediately before writing the gate. The climate start
adds no wake, other command, role, route or enrollment writer. The skipped
notice is outside the three parking notice slots.

Accepted trade-offs: gate files are never removed (one small file per trip), and
the battery guard runs once, on the first in-window poll, so a transient stale
or low reading skips climate for that trip for good.
