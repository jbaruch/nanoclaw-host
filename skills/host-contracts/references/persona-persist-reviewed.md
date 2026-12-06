# Reviewed Persona Persistence

The runtime owns the exact MCP schemas and the Main authorization check.
Use the reviewed workflow only when both the runtime and the Admin caller
support it. Do not fall back to editing the live persona or pushing to main.

## Submit

For an operator-approved proposal, prepare the complete UTF-8 bytes outside
the read-only live persona directory. The allowed basenames are `SOUL.md`
and `SOUL-untrusted.md`. Call `persist_global_file` with `files` mapping
each basename to `{baseBlob, content}`. The host rejects stale base blobs,
limits the change to those files, and uses an ordinary reviewed PR.
The optional `message` sets the commit message and defaults to
`soul: review approved persona updates`.

The MCP response contains JSON text. `outcome: pending` returns a
`pullRequestUrl` and a `files` map from changed basenames to intended Git
blob IDs. Keep the proposal pending and preserve both fields unchanged.
`outcome: no_op` means main already held the exact proposed bytes and
returns no `files` map. An MCP error does not record an applied change.

## Verify

After the ordinary merge and deployment, use a fresh agent and call
`verify_global_persona` with the full `files` map and original
`pullRequestUrl` from the pending receipt. Omit the URL only following
an explicit `no_op` and pass the intended blob IDs for that submission.
The host checks reviewed merge bytes when a URL is supplied, current
default-branch bytes and the live mounted copy.

Record an applied decision only on `outcome: verified` with
`verificationKind: reviewed_merge` for a pending receipt or
`verificationKind: matching_bytes` after an explicit `no_op`. On
`outcome: unverified` (which includes a `reason`), a missing or unexpected
`verificationKind`, unavailable tools or any error, leave the proposal
pending.
