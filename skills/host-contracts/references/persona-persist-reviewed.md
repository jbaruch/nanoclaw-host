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

`pending` returns a `pullRequestUrl`, not an applied change. Keep the
proposal pending and preserve the URL and intended blob IDs.
`no_op` means main already held the exact proposed bytes. An error does
not record an applied change.

## Verify

After the ordinary merge and deployment, use a fresh agent and call
`verify_global_persona` with `files` mapping basenames to intended Git
blob IDs and the original `pullRequestUrl`. Omit the URL only following
an explicit `no_op`. The host checks reviewed merge bytes when a URL
is supplied, current default-branch bytes and the live mounted copy.

Record an applied decision only after `verified`. On `unverified`,
unavailable tools or any error, leave the proposal pending.
