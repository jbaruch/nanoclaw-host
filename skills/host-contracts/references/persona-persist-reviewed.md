# Reviewed Persona Persistence

The Host owns the MCP schemas, the Main authorization check, and the exact
approval binding. The live persona is read-only. Never edit or apply it
locally, push to main, call `persist_global_file` directly, or ask for a
manual confirmation token as a fallback.

## Readiness

Use the native path only from an eligible interactive owner turn in the
registered Main Telegram chat. Before preparing or sending proposal bytes,
check that the current schemas advertise the persona `persist_global_file`
owner operation on `send_message` and both `nativeApproval` and `cardHandle`
on `verify_global_persona`. Call `verify_global_persona` with only
`{"nativeApproval":"readiness"}` and require the Host's successful JSON result
`{"nativeApproval":"persona_card_v1"}`. A generic `owner_operation` schema
is not enough. If the surface or API is ineligible, unavailable, unsupported,
or mixed-version, stop and leave proposals pending.

## Request owner approval

Prepare the complete proposed UTF-8 bytes outside the live mount. The only
allowed basenames are `SOUL.md` and `SOUL-untrusted.md`. Call `send_message`
once with `owner_operation` containing `type: "persist_global_file"` and a
`files` map from each basename to `{baseBlob, content}`. Pass the prepared
request unchanged, with at most a same-chat `reply_to` or `topic`. Keep full
text inside the payload. Do not add message text, custom buttons, a chat
override, or an approval flag.

The Host binds the exact proposal and base blobs to a one-use card for the
registered owner and the acknowledged Main chat, topic, and message. The
owner has ten minutes to approve by the card's button or its bound quoted
approval. This authorizes only the bound submission. The Host rejects stale
bases and submits an ordinary reviewed PR or returns a no-op. Approval
neither merges the PR nor applies the persona or records a decision.

Require one successful MCP JSON text result with `outcome: awaiting_approval`
and the issued `cardHandle`. This is issuance, not a submission receipt.
Retain it in trusted conversation context with the original proposal IDs by
target and the intended Git blob IDs. Keep the handle out of user-facing
text and logs. Leave all approvals pending. Do not poll, schedule a follow-up,
or replay the request. Keep IDs on outstanding cards or open PRs out of new
approval requests, including bulk approval.

## Read the submission receipt

On explicit owner follow-up in the eligible Main chat, recover exactly one
original handoff from trusted context. The owner's reply may identify it but
cannot supply or replace its handle, receipt, IDs, or blobs. Select only its
original IDs still pending for their original targets. If none remain, or
the handoff is missing or ambiguous, stop without lookup.

Call `verify_global_persona` once with only the original `cardHandle`. Do
not pass a chat, topic, message ID, file map, or PR URL. Readback cannot
execute another approval. Use only the direct, successful MCP response
containing one JSON text result. Neither the Telegram card nor its execution
status is a receipt.

- `awaiting_approval` or `approval_running` leaves all approvals pending.
  Report the state without retrying in the same turn.
- `pending` must include the canonical Core `pullRequestUrl` and a nonempty
  `files` map from only submitted basenames to Git blob IDs. Preserve the URL
  and full returned map unchanged. The receipt covers only basenames whose
  returned blob equals the original intended blob. Associate only the
  selected IDs targeting covered basenames with the PR. Keep other IDs
  pending and report them as unverified, even if their base and intended
  blobs match. Omission or a blob mismatch is not a no-op and does not
  authorize replay.
- `no_op` has no URL or `files` field and means main already held the exact
  proposed bytes. Use the original handoff for byte verification. If the
  owner explicitly asked to verify a PR, report that no PR was submitted
  instead.
- `expired_unused` has no URL or `files` field. Only the Host may return it
  after it matches the exact original card, owner, and chat scope and verifies
  a durable expiry at or after the deadline with no claim or outcome. The
  deadline alone does not prove expiry, and an inconclusive lookup or contested
  transition is unavailable. Readback executes no approval. Keep the proposals
  pending and clear only the outstanding attempt for that exact expired card.
  A later explicit owner request may prepare a fresh card for eligible IDs
  after reconciling other attempts. Never retry automatically or reuse the
  expired approval.
- For an invalid, mismatched, or unknown receipt, any other expired, stale, refused,
  or failed card, unconfirmed delivery, or any tool error, leave approvals
  pending. A refusal is not a proposal rejection. Reconcile the existing card
  and any PR before a new owner-requested attempt. Do not automatically retry.

## Scheduled PR receipt read

Before reminders, existing scheduled brief-cleanup in registered Main may
recover a PR receipt for one unambiguous retained issuance with original IDs
still pending for their original targets. Require the installed runner schema
to advertise `nativeApproval: "resolvedReceipt"`. Send exactly that mode and
the original `cardHandle` to `verify_global_persona`, once per eligible card
in the pass. The Host reads the already-resolved, owner-bound callback using
the same card and receipt checks as interactive readback. This mode only
returns a finalized `pending` PR receipt. It cannot claim, expire or replay
a card, including one past its deadline.

Use only the direct successful single Host JSON result. Preserve its canonical
URL and entire file map, and select only original pending IDs whose target
blob matches the intended blob. Leave all other IDs pending. On any unavailable
receipt or mixed-version surface, keep the handoff and continue. Never fall
back to interactive readback, clear a card or submit during cleanup.

## Verify and record

A native card check may verify its pending PR in the same owner turn. Scheduled
brief-cleanup may verify it before reminders using only one unambiguous original
handoff and its retained or freshly read Host PR receipt. This grants no
approval, submission or replay. Match any requested URL to the original Host receipt. After normal merge and deployment, use a fresh
Main agent and call `verify_global_persona` with the original
`pullRequestUrl`, the entire receipt `files` map unchanged, including any
unchanged basenames present in an older receipt, and `targets` listing the
covered basenames. The Host proves the whole PR: merged, every changed path
is in the receipt files, and its merge tree holds every receipt blob. It
checks current default-branch bytes and the live mounted copy only for
`targets`; omitted `targets` means every receipt file. Record applied
decisions only for covered, still-pending IDs on `outcome: verified` with
`verificationKind: reviewed_merge`.

For an explicit owner request to verify a known pre-cutover PR with no card
handle, use the same verification-only path if the trusted original pending
receipt and original proposal ID association are available. A bare PR link,
pasted or forwarded receipt, or reconstruction from the PR or live files is
not evidence. Do not prepare edits, submit, or look up a card. This path is
not a fallback for a missing or failed native handoff or a prior no-op.

Only after an explicit native `no_op` receipt, verify with the original
intended blobs for that submission and omit the URL. Record applied decisions
only for covered IDs on `outcome: verified` with
`verificationKind: matching_bytes`. A byte match alone does not prove review
of a PR.

On `outcome: unverified`, a missing or unexpected `verificationKind`, an
unavailable or mixed-version API, or any error, report the available reason
and leave the affected proposals pending. Verification does not authorize
resubmission.
