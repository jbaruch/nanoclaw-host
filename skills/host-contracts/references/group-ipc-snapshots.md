# Group IPC Snapshots

Contract: group-task-snapshot-v3

## Owner and Versions

- Host `jbaruch/nanoclaw` owns `/workspace/ipc/current_tasks.json` and `/workspace/ipc/available_groups.json`; `src/group-snapshots.ts` writes both projections.
- During the compatibility rollout, task projection protocol `group-task-snapshot-v3` accepts legacy top-level arrays with record versions 0/1, unchanged published version-2 envelopes and the current version-3 envelope below. After the verified writer cutover, retire legacy arrays and version-2 envelopes from projection readers' accepted set as required below.
- A version-3 envelope has exactly `schema_version`, `group_folder`, `generated_at`, `capabilities` and `tasks`.
- `schema_version` is integer 3; `group_folder` is the actual registered receiving folder, using the folder syntax below; `generated_at` is the host's canonical UTC ISO-8601 timestamp with milliseconds.
- `capabilities` has exactly boolean `floating_once` and `floating_cron`. The compatible host produces these declarations from its implementation, never caller input or a mutable readiness flag.
- `tasks` is a complete array of version-3 task records for that receiving view. Empty arrays remain complete; the envelope can declare feature support without inventing a task.
- Version-3 records retain every version-1 field and required `schedule_timezone`. Their `schema_version` is integer 3. The finite historical retention grammar below belongs to version 3, not the published version-2 format.
- Published version-2 envelopes retain the same five envelope fields, integer version 2, boolean capabilities and exclusively version-2 rows. Their original strict usable-record grammar remains unchanged; expanded historical forms never become version-2 records.
- `schedule_timezone` is the actual stored null, literal `local` or valid IANA name. Do not synthesize it from current timezone, prompt, next run or missing source data.
- Current interval and offset-aware once inputs have null timezone. A zone-bearing once retains its strict offset-free wall time; a local cron retains its actual cron expression. Preserve the finite historical inventory cases below without turning them into new scheduling inputs.
- Every record version follows the structural field contract below. The table defines usable selected-record proof; the retained historical cases below remain read-only inventory. Unknown source values remain unknown; no field receives an invented default.
- `context_mode` is the actual `group` or `isolated` value, never a default inferred from prompt or script.
- Legacy task records have absent `schema_version` or integer `schema_version: 0` and the same original fields below except `context_mode`; that field is absent or ignored in version 0 and supplies no context-mode proof.
- Malformed legacy source values may be copied unchanged; they supply no usable effect proof and receive no fabricated identity, context, timestamp or other default.

| Task field | Presence, JSON type and format for a usable record |
| --- | --- |
| `schema_version` | Required integer 3 for a version-3 envelope row; integer 2 for unchanged version-2 rows; integer 1 for version 1; absent or integer 0 for legacy version 0 |
| `id` | Required nonempty string containing the exact native task id; opaque, no default |
| `groupFolder` | Required string naming the registered folder; native folder syntax is `[A-Za-z0-9][A-Za-z0-9_-]{0,63}`, with reserved `global` excluded |
| `prompt` | Required stored prompt string; historical serialized Buffer values may be displayed defensively but never satisfy an exact string binding |
| `script` | Optional string or null; omission/null means no script; native refreshers may omit an empty string, which supplies no executable-script proof |
| `schedule_type` | Required string `cron`, `interval` or `once` |
| `schedule_value` | Required string: native cron expression, decimal interval milliseconds or native ISO-8601 once value; legacy once values may use host-local time |
| `context_mode` | Required version-1/2/3 string `group` or `isolated`; absent/ignored in version 0 |
| `schedule_timezone` | Required actual null, `local` or valid IANA string in versions 2/3; absent/unproven in legacy versions |
| `status` | Required stored string `active`, `paused` or `completed`; cancellation removes the task |
| `next_run` | Required native ISO-8601 timestamp string or null; no fabricated next run |

## Available Groups Projection

`/workspace/ipc/available_groups.json` is versioned independently of the task projection. The envelope retains `schema_version`, the `groups` array and UTC ISO-8601 `lastSync`. The version-2 group shape adds only the optional `effectiveSessionCaps` field described below. Version 1 stays unchanged.

Compatible readers accept an explicit JSON integer `schema_version` of 1 or 2 on the envelope and require the same explicit integer on **every** row. Accept only 1/1 or 2/2, including when checking unregistered rows. An otherwise valid empty array needs only a supported envelope version. Missing, non-integer, unsupported or mixed versions invalidate the whole projection. Do not skip a mismatched row, infer a version or reinterpret invalid input as a valid empty inventory.

| Group field | Presence, JSON type and format |
| --- | --- |
| `schema_version` | Required integer literal 1 or 2, exactly matching the envelope |
| `jid` | Required nonempty opaque native chat-id string |
| `name` | Required native display-name string; no identity or approval authority |
| `lastActivity` | Required native ISO-8601 activity timestamp string |
| `isRegistered` | Required boolean |
| `folder` | Required registered folder string when `isRegistered` is true; otherwise optional, with no default; same folder syntax as task records |
| `containerConfig` | Optional host registration-config object; never caller-supplied role authority |
| `requiresTrigger` | Optional host registration boolean; no synthesized default |
| `effectiveSessionCaps` | Optional in version 2, only on registered rows in the Main view. When present, a JSON object containing exactly `tokenCap` and `turnCap`, both finite JSON numbers. No cap proof in version 1. |

The values are the effective configured limits at the last snapshot write, not a live query. The Host uses the same folder-based resolver as enforcement. It resolves each cap independently, honoring a valid positive override and otherwise using that cap's configured Host default. A resolved nonpositive value means that cap is disabled. Omission means unknown, and a version-1 row supplies unknown caps even if it contains an undeclared field with that name. Malformed cap data supplies no usable cap reading. Never substitute zero, infer effective values from raw `containerConfig`, or apply reader defaults.

Build the configured-cap inventory only from validated registered rows in the protected Main projection. Ignore top-level JID-keyed agent scratch entries for both scope and caps. A missing, malformed or unsupported projection is not a successful empty inventory and does not trigger work. The projection carries no usage counters or pending-reset state. It grants no new identity, role, approval, tool, reset or effect authority and no direct Host database access. Do not fall back to SQLite or widen mounts or IPC access to obtain caps.

## Retained Historical Inventory

Separate a complete read-only inventory from a selected task's usable effect proof. The expanded historical grammar below applies only to current version-3 envelopes and records. Legacy arrays with record versions 0/1 and published version-2 envelopes retain their original grammar during compatibility; these newly accepted historical forms never become usable old-version effect or absence proof. Preserve unsupported old rows unchanged and hold that readback until the host supplies the current projection. Never drop a historical row, rewrite its schedule or infer a missing timezone to make an inventory usable.

The following complete version-3 historical records can remain in an inventory without supplying new effect proof:

- Stored `status: cancelled` is a retained historical tombstone. Keep its id present; it is not authoritative native removal, active creation or permission to re-arm an effect. Current native cancellation still removes the task.
- A once record with null timezone may retain a calendar-valid `YYYY-MM-DD`, or `YYYY-MM-DD` followed by `T` or one space and `HH:mm[:ss[.fraction]]`. Preserve the literal. Arbitrary human date strings and invalid calendar/time components are not accepted by this compatibility path.
- A strict valid offset-aware ISO once value may retain an actual historical named IANA timezone. Preserve that name; do not replace it with null or reinterpret it as floating. The literal `local` does not qualify for this historical exception.
- An interval may retain its actual nonempty stored string when the native `parseInt(value, 10)` result is a finite positive safe integer, including historical fractional or suffix forms. Preserve the full string; do not replace it with the parsed integer. A selected isolated watcher still requires the exact declared decimal interval contract.

These cases do not relax required fields, JSON types, supported record versions, unique ids, actual scope, stable attachment or freshness. Partial records, unknown forms and malformed native declarations still hold the operation. A complete retained inventory can establish that a selected id is absent only by retaining and checking every id; a cancelled or unusable selected row is still present.

Creation, native wake, watcher binding and cancellation recovery separately validate the selected task's usable status and its exact intended schedule, timezone, context, script and prompt. Historical retention does not verify creation, authorize a claim/send, re-arm an uncertain cancellation or enable a native reminder from a historical row. A capability declaration describes the installed host implementation, not those historical rows' execution or delivery.

## Native Scheduling Declaration

Read the installed `jbaruch/nanoclaw-host` provider's declared group-IPC rule and this complete reference before selecting native scheduling. The rule's `taskSnapshotContract` marker is `group-task-snapshot-v3`. A source checkout, copied document, tool listing, caller-supplied JSON or probe task supplies no installed capability proof.

A complete, fresh, scope-matching version-3 envelope on the protected host projection can declare current host floating support. Supported legacy arrays and published version-2 envelopes remain read-only compatibility inputs and do not enable new native plans. A legacy array supplies no timezone proof. Malformed, unsupported, linked, stale or rebound input holds the operation; it is not an empty inventory or a successful fallback. Validate every record and unique native id before effect readback or absence proof.

Capability-only discovery distinguishes the absence of a current declaration from effect proof. After fixed-path, bounded regular-file, single-link and unchanged held/named attachment checks, a legacy top-level array means unavailable for native selection even if its age or row content cannot prove an effect. That discovery result never validates the array for creation, cancellation or absence; those readers still require the complete supported inventory and operation freshness. Malformed, unsupported or stale native envelopes remain refusals, not a successful fallback.

The projection must be protected against writes by its consuming container through every alias before capability selection or effect readback. Trusted/Main mount the fixed IPC directory read-only, with only the existing canonical outgoing messages/tasks and own-session input directories writable, except for the registered Main-only reviewed persona submission child described below. Preserve untrusted visibility and repair-lane isolation; refuse additional writable aliases intersecting host IPC authority. A file bind alone is insufficient when atomic replacement would leave a reader on an old inode. Before accepting version 3 for new native capability, check native read-only mount evidence on the held projection descriptor (`os.fstatvfs(fd).f_flag & os.ST_RDONLY` in the Python consumer); numeric ownership/mode or a caller flag does not establish this. Refuse a writable or indeterminate channel. This check proves the current channel, not an arbitrary executable; the verified cohort and alias guard remain required.

The declaration supplies no owner identity, approval, task creation, execution or delivery proof. It does not assert inspection of an arbitrary agent executable. Verify the actual compatible host and MCP images, all consumers and retired old SDK sessions through the ordered rollout before enabling native selection. Use only the fixed host projection and actual runtime context; no caller path, role or capability selector.

### Reviewed persona submission ingress

Keep the fixed IPC directory read-only. A compatible Host may provide the
single additional writable child `/workspace/ipc/persona-requests-v1` only
to registered Main. Do not give it to Trusted, Untrusted, or repair lanes,
or permit writable aliases to Host IPC state. This child accepts only the
reviewed persona proposal and the content-free native readiness probe
defined in [Reviewed Persona Persistence](persona-persist-reviewed.md).
The Host takes Main identity from the IPC directory, not the request.
This mount grants neither approval nor a direct persona write.

Only the compatible Host provisions the child. Require a successful
readiness probe there before submitting proposal bytes. Never fall back to
the general task queue for a native proposal. The Host rejects invalid or
oversized ingress and consumes sensitive request files before dispatch,
without moving their contents to an error archive. Keep results on the
existing own-session reply path. Rejected or uncertain attempts do not
authorize replay.

## Visibility and Context

- Main sees all task records; trusted groups see their own; untrusted groups receive no task snapshot.
- Only Main receives populated group records; other trusted groups receive an empty group array and untrusted groups receive no group projection.
- The host supplies `NANOCLAW_CHAT_JID`; its SDK context supplies `NANOCLAW_GROUP_FOLDER` and `NANOCLAW_IS_MAIN` from the registered group.
- Prechecks may run before SDK-only context exists; use only the validated Host group projection for their folder lookup, matching the actual Host chat JID to its registered folder.
- Never synthesize role variables or derive human identity, owner approval or tool authority from a snapshot.

## Reader and Effect Proof

- During the compatibility rollout, accept legacy task arrays with record versions 0/1, unchanged version-2 envelopes and complete version-3 envelopes read-only; refuse unsupported versions and malformed, partial, linked or concurrently changed gate input. Legacy-array and version-2 effect reads end with the verified retirement step below.
- Match an envelope's receiving `group_folder` to actual host-derived context; preserve Main-all, trusted-own and untrusted-none filtering.
- Require actual version-2/3 `schedule_timezone` for zone proof; legacy records never establish it.
- Require both `generated_at` and stable file freshness at least as new as the scheduling operation before accepting version-2/3 effect readback.
- Publish each complete snapshot atomically with normalized agent ownership and private permissions before exposing bytes; preserve structural ancestors and unrelated paths.
- Require a complete, valid group projection with exact envelope-row version parity for registered-scope proof. Cap values do not participate in JID-to-folder binding.
- Require a supported version-1/2/3 record, the exact own task id/group, active status, schedule, isolated context, script and prompt before accepting an isolated watcher binding.
- Verify snapshot freshness against the actual scheduling attempt or binding before effect readback.
- A fresh complete absence after that operation can confirm no task remains without issuing another cancellation.
- After issuing native cancellation, require fresh authoritative removal before reporting that operation successful.
- Native own-task cancellation uses `{type: "cancel_task", taskId}`; host `src/ipc-handlers/tasks.ts` derives authorization from the source folder, never caller-supplied role flags.
- These projections grant no write or migration access to the underlying host database.

## Exact Main Own-Group Task Readback

NanoClaw #1610 adds an optional `task_id` to the existing MCP `list_tasks`
tool. With no ID, the listing remains diagnostic and supplies no inventory,
absence, timezone, capability or effect proof. With a nonempty exact native ID,
the Host reads a single persisted task through the existing task IPC. It returns
a row only when the Host identifies the IPC source as Main and the row's stored
`group_folder` matches that source folder. Main's broader diagnostic view does
not permit cross-group exact reads. Trusted and untrusted non-Main callers
cannot read even their own rows through this path. A known session routes the
request-correlated private reply, but neither the session stamp nor caller
payload grants access. The operation does not change the task or widen any mount,
IPC, database, or mutation access.

A successful legacy exact-ID reply is one JSON object with exactly these nine
persisted fields, in the existing order:

| Field | Stored value |
| --- | --- |
| `id` | Exact native task ID |
| `schedule_type` | Native schedule kind |
| `schedule_value` | Literal schedule value, without normalization |
| `schedule_timezone` | Stored `null`, literal `local`, or named zone, not the currently resolved timezone |
| `status` | Stored `active`, `paused`, or `completed` status |
| `script` | Stored precheck script value or `null` |
| `context_mode` | Stored `group` or `isolated` mode |
| `prompt` | Full stored prompt, without a diagnostic preview or truncation |
| `agent_model` | Stored model override or `null`, not the effective default model |

Preserve stored nulls and literals. Do not infer a timezone, substitute defaults,
or treat missing or unusable values as matching. An unavailable reply, including
a missing or out-of-scope ID, or a timeout supplies neither a row nor absence
proof. This is not a snapshot envelope, inventory or capability declaration.

Treat exact-ID readback as nonauthoritative for scheduling effects until a Host
plugin version that explicitly covers this path is installed and its Group IPC
Snapshots rule and reference have been read. A source checkout, published but
uninstalled release, or successful JSON reply does not satisfy that gate. With
matching installed authority, require the fresh Host-correlated reply to bind to
the actual scheduling attempt and the exact own task ID. Compare the stored
schedule, timezone, usable status, script, context, full prompt, and model
override to the intended values. A mismatch or unproven binding holds the
operation. A match proves persisted task state only, not execution, delivery,
or authorization to replay an uncertain effect.

### Continuation cycle readback (#1623 draft)

`list_tasks` accepts an optional boolean `include_continuation_cycle_id`.
When the selector is omitted or `false`, preserve the legacy behavior. An
omitted `task_id` takes the existing diagnostic listing path without readback
IPC. An explicit empty `task_id` remains a legacy input validation error, not a
diagnostic listing. A successful exact-ID read returns the same nine fields,
even when the row has a stored cycle ID.

Only `include_continuation_cycle_id: true` requests the additional field and
requires a nonempty exact native `task_id`. If the opted-in call lacks a valid
exact ID, reject it without falling back to diagnostics or sending readback
IPC. Reject a non-boolean selector without coercion. On the existing exact-ID
IPC, forward `includeContinuationCycleId: true` only for the opt-in. The Host
also validates the selector and refuses malformed direct IPC without returning
a row.

The selector changes only the reply fields. Keep the exact lookup and the same
Host-derived Main source, stored own-group match, and request-correlated private
reply to a known session. A successful opted-in reply is one JSON object with
the same nine fields followed by `continuation_cycle_id` as the tenth field.
The key is always present on this form, with the literal stored string or JSON
`null`. Read it from the persisted task row. Do not derive it from the request,
prompt, task ID, snapshot or runtime environment. The legacy reply never
includes the key, even as `null`.

This opt-in is not a capability declaration. It changes neither
`taskSnapshotContract: group-task-snapshot-v3` nor any snapshot schema,
projection field, capability, visibility, mount or access boundary.

For continuation verification, require installed Host authority that explicitly
covers the opt-in and verify the matching Host and MCP runner before enabling
the consumer. A continuation-only request requires the fresh correlated ten-field
reply. If the history selector is also used, verify the eleven-field reply
described below. Match the stored cycle ID to the intended cycle in addition to
the other persisted fields. A
nine-field reply, missing cycle field, `null`, or a different cycle ID leaves
the continuation unverified even when the full prompt matches. Do not fall
back, retry an uncertain scheduling effect or synthesize the field.

### Retained work-evidence failures

On `list_tasks`, opt in with `evidence_check_window: {from, to}` and a
nonempty exact `task_id`. The window accepts exactly those two string keys.
Without an exact ID, reject the opt-in without a diagnostic listing or Host
IPC. The MCP runner forwards the window as `evidenceCheckWindow` on the
existing exact-ID IPC. The Host validates it and uses the same Host-derived
Main source, stored own-group match and request-correlated private reply to a
known session. The caller cannot select a group or grant itself access.

Both bounds must be canonical UTC timestamps in `YYYY-MM-DDTHH:mm:ss.sssZ`
form. The window must be nonempty and at most seven 24-hour days. It includes
`from` and excludes `to` by stored `scheduled_for`, not completion time.
Only the Host queries the ledger, scoped to the exact task ID, stored group
and current task incarnation. Edits retain the incarnation. Recreating an ID
after cancellation or pruning starts a new one. Unmarked legacy rows and
earlier incarnations are excluded, not attributed to the current task.

A successful opt-in appends only `evidence_check_history` to the existing
reply, after `continuation_cycle_id` if that field was independently requested.
With neither opt-in, the exact-ID reply keeps its original nine fields. The
no-ID diagnostic listing is unchanged.

```json
{
  "evidence_check_history": {
    "schema_version": 1,
    "occurrences": [
      {
        "task_id": "example-task",
        "scheduled_for": "2024-01-01T00:00:00.000Z",
        "outcome": "evidence_check_failed"
      }
    ]
  }
}
```

The history object and occurrence entries have exactly the keys shown.
The Core #1866 candidate checks up to 500 scoped rows across all outcomes and ledger versions,
plus one to detect overflow. Every scoped row must have a ledger schema version
explicitly supported by the installed producer and a canonical `scheduled_for`
key before filtering. The [Run Ledger contract](run-ledger-contract.md) defines
the persisted marker, its lifecycle and the rollout gates. The candidate
accepts ledger versions 1 and 2 for scoped validation and emits only
attributable v2 `failed` rows whose error begins with the exact case-sensitive
`evidence-check:` prefix, ordered by ascending `scheduled_for`. No raw
error, result, evidence text or incarnation marker is added. The reply stays
version 1. Deduplicate overlapping windows by
the exact `(task_id, scheduled_for)` pair. A later successful occurrence does
not erase an earlier failure, but a superseded attempt at the same occurrence
is not retained as separate history.

Malformed or invalid windows, missing task incarnation, an unreadable ledger,
overflow, unsupported ledger row versions or noncanonical keys in the scoped
query produce an error-only private reply, not a task row or partial history.
Missing or out-of-scope tasks and unknown or missing session stamps retain
the generic error `Task readback unavailable for this ID and group.` The
default session can receive only that error when the stamp is unknown or
missing. An invalid request ID gets no reply. A timeout, error, missing
history field (including a legacy reply), malformed
history or unsupported history version is unavailable, never an empty
success. An explicit empty version-1 array means only that no matching
retained, attributable failures were found in that window.

Follow the [Run Ledger rollout and rollback order](run-ledger-contract.md#rollout).
This contract does not establish installed producer or reader support.
If support is missing or rolled back, keep the consumer inactive.
This is read-only diagnostic evidence, not complete history, absence, success
or delivery proof. It grants no scheduling, retry, replay, send or other action
authority and does not change snapshot schemas, mounts, access or the ledger.
Do not fall back to a direct ledger read or migrate retained rows.

## Exact-Text Anchored One-Shot Reminders

Admin's installed plain-reminder renderer covers a direct owner request in the
current Main Telegram chat for an anchored `once` reminder. The owner supplies
the final plain text. Pass the named IANA timezone and an explicit `agentModel`.
Keep the existing Host authorization and exact-operation approval for the full
request, including its script and model.

Use `jbaruch/nanoclaw-admin`'s installed
`skills/schedule-task/scripts/render-plain-reminder.py`, declared by
`skills/schedule-task/SKILL.md` Step 5. Pass the exact text as one JSON string on
stdin. The renderer writes one JSON object with a `script` field and exits 0.
A null script refuses the exact-text branch. Malformed input or a read failure
exits 1 with a diagnostic and no script. It schedules nothing.

The returned fixed Bash precheck emits one JSON line:
`{"wake_agent":false,"data":{"message":"<exact text>"}}`. The Host delivers
`data.message` once without a model wake. The precheck reads no runtime data and
makes no outbound calls. Preserve the normal prompt and mirror reference.
Renderer refusal before submission uses the existing model path. An uncertain
result after submission grants no retry or fallback.

This branch excludes floating, recurring, and cross-chat reminders. Keep their
existing dispatch contracts. Core's scheduler occurrence regression for literal
nested precheck messages and Admin's `tests/test_plain_reminder_transport.py`
cover this wire offline. They do not stand in for live delivery evidence.

## Accepted Native Dispatch Metadata

The existing host `ContainerInput.taskOccurrence` has exactly `taskId` and canonical UTC `scheduledFor`. Forward that same host scheduling metadata to prechecks through `nativeContextEnv` as `NANOCLAW_TASK_OCCURRENCE`, matching its existing MCP use. Missing or malformed metadata supplies no accepted dispatch basis. Never manufacture environment values or treat them as a role, owner approval, send acknowledgment or effect attestation.

A native floating once precheck matches its immutable reminder/task contract against complete fresh version-3 readback: the same native id, local timezone, once wall time, prompt/script/context and the host's pre-dispatched completed row whose retained `next_run` equals `scheduledFor`. Evaluate its accepted due instant in UTC and use the existing durable once claim. Do not repeat hourly fallback's current-zone eligibility check after native dispatch; a timezone change after dispatch must not permanently discard the one-shot. Preserve unknown outcomes, existing claims and no-replay cancellation/mirror handling.

For native recurring dispatch, keep `taskOccurrence` unchanged. A separate optional `ContainerInput.taskDispatch` has exactly integer `schema_version: 1`, the same `taskId`, canonical UTC `scheduledFor` and valid IANA `timezone`. Capture the actual effective scheduling zone in the same synchronous eligibility decision before pre-advance/enqueue; preserve it through queueing and awaits. Never infer an old dispatch zone from UTC or a later timezone read. Forward this record as `NANOCLAW_TASK_DISPATCH`; omit absent legacy metadata and clear inherited values before forwarding actual host context. Malformed present metadata refuses.

A native cron precheck requires matching occurrence/dispatch coordinates and fresh complete own row-3 readback with the immutable cron/local/context/script/prompt contract. Derive its logical date from accepted `scheduledFor` in captured `timezone`, then use the existing locked date-occurrence claim. Do not retag the date or run hourly fallback eligibility against a later current timezone. Missing, historical unbound or mismatched metadata holds without guessed fallback, reset or effect replay. The scheduling declaration does not replace these bindings.

This metadata does not prove a live owner request, historical timezone transition, send or delivery. Keep those acceptance claims separate. Existing fallback and pinned entries retain their original versions and behavior; no automatic conversion, rekey, migration or reset is authorized.

## Terminal Cancellation Readback

- Native `cancel_task` accepts `task_id` and optional `request_id`.
- Retain the actual attempt id in its returned JSON.
- Request identities follow `TASK_CANCEL_REQUEST_ID` in host-owned `src/task-cancel-result.ts`; the co-shipped MCP reader is `container/agent-runner/src/task-cancel-result.ts`.
- The host writer is `src/ipc-handlers/tasks.ts`; `docs/task-cancellation-results.md` owns the complete schema, compatibility and failure semantics.
- Schema 1 has exactly `schema_version`, `request_id`, `task_id`, `outcome` and UTC `observed_at`.
- Outcomes are `cancelled`, `absent`, `failed`, `denied` and `uncertain`; only a correlated terminal `failed` result supplies definite non-application proof for recovery.
- Require fresh complete task readback at least as new as `observed_at`, the same own id/group and exact intended schedule/context/script/prompt before recording one new cancellation attempt.
- A valid active, paused or completed own task may be cancelled; isolated scheduling admission still requires active status.
- Task presence, queue acknowledgment, timeout, denial or uncertain output never permits automatic replay.
- A receipt supplies no operator identity, approval, cross-group access or task-database write authority.
- Runtime host and MCP readers deploy together.
- Preserve old fire-and-forget IPC clients.
- Regression coverage: host `src/ipc-auth.test.ts` and `container/agent-runner/src/task-cancel-result.test.ts`; consumer `jbaruch/nanoclaw-admin` `tests/test_watcher_workflow.py`.

## Rollout and Verification

- Publish and install this authority before enabling cross-plugin consumers.
- First publish compatible Admin readers for legacy arrays and envelopes 2/3, reminder entry readers for retained versions and the new native version, and the matching Host authority.
- Ship Core's compatible agent reader and existing dispatch-metadata forwarding while the host still writes legacy arrays. Canonically deploy this compatibility cohort and retire old SDK sessions before activating envelope 3.
- Then ship and deploy the host envelope-3 writer and actual zone projections. Verify actual installed reader/writer bytes, scope, fresh empty/nonempty version-3 envelopes and matching MCP support before native selection.
- Publishing a reader or merely building an image does not retire an old live reader. Preserve old-version support through the rollout window.
- After verifying that every live writer produces envelope 3 and every receiving reader supports it, ship and deploy projection readers that remove legacy arrays and version-2 envelopes from their accepted set. Verify the installed readers and retire the compatibility SDK sessions before closing the rollout window. Unsupported old projections then hold effect reads and require a current host refresh; they never establish absence or authorize fallback effects. This retirement does not remove retained historical rows inside envelope 3 or change the separate legacy reminder-entry store.
- New native reminder entry versions activate only with the supported native declaration. Compatibility fallback and pinned writers keep their existing versions; preserve every retained entry and uncertainty gate.
- Do not use a probe task, forged role/environment, live timezone change or manufactured owner decision to satisfy rollout proof. Real task effects and owner interaction require their own authorized acceptance.
- Keep a new producer inactive when its required proof is unavailable; never invent missing context or versions.
- Regression coverage: `jbaruch/nanoclaw` `src/group-snapshots.test.ts` and `container/agent-runner/src/format-task-row.test.ts`; watcher consumer coverage lives in `jbaruch/nanoclaw-admin` `tests/test_watcher_workflow.py`.

### Available Groups Version 2 Cutover

1. Publish and install this Host authority and deploy compatible group readers while the writer still emits unchanged version 1. Verify that installed readers accept both 1/1 and 2/2, preserve existing validation and registered JID-to-folder binding (including Admin Heartbeat), and treat version-1 caps as unknown. Upgrade or retire all incompatible readers, including old installed copies and live sessions. Publishing or building alone does not complete this step.
2. Only after verifying reader compatibility, enable the Host version-2 writer. Use the same fixed protected path and existing atomic publication. Only the Host may replace the admitted version-1 snapshot, preserving admitted scratch entries without granting them authority. Verify parity, optional cap behavior and unchanged visibility in the actual deployed cohort.
3. Keep readers dual-compatible through cutover and rollback. Account for a retained version-2 file before returning to a version-1-only writer, which refuses that preimage. Do not retag retained bytes or ask a consumer to rewrite the projection. Until the reader-first gate is met, leave version-1 output unchanged and do not emit caps.

## Browser jobs

Use only the attempt-bound signed operations and private result projection in the browser contract. Grant no additional writable Host-state mount or snapshot authority. See [Asynchronous browser workers](browser-profile-storage.md#asynchronous-browser-workers).
