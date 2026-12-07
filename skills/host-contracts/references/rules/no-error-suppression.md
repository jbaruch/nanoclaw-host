---
alwaysApply: true
---

# No Error Suppression

## Forbidden constructs

- `|| true`
- `2>/dev/null`
- Empty `catch {}`
- Any other form of silent error swallowing

## Required behavior

- If a script step fails, the script MUST exit non-zero
- The failure MUST surface on stderr with enough context to diagnose
- Logs MUST retain the failing command's exit code and its error output

## Private browser diagnostics

- Narrow exception for `agent-browser` output that may contain credentials or page content.
- Preconditions (all required):
  1. Terminal failures stay non-zero and surface on stderr; Social's existing partial-read contract retains its declared failure payload.
  2. Diagnostic output and existing task-error or `read_failures` carriers retain the operation and available process exit, allowlisted native code, bounded OS errno and known exception kind.
  3. Facts come from caller/process metadata or a validated native error form. Omit raw driver prose, URLs and arguments.
  4. Stderr or the aggregate failure message supplies a fixed repair instruction. Never infer an omitted cause.
  5. Entrypoint tests retain these facts and exclude private driver text.

## Private notification retention diagnostics

- Applies only to the co-shipped `jbaruch/nanoclaw-admin` pair described in
  [Same-channel LinkedIn retention contract](https://github.com/jbaruch/nanoclaw-admin/blob/08824c8f2440112778e28bc46108af04650dde31/skills/email-surface/references/social-notification.md#same-channel-linkedin-retention-contract).
  The caller is `skills/email-surface/scripts/list-pending-emails.py`
  (`linkedin_owner_command`, `retain_linkedin`), and the target is
  `skills/social/scripts/social.py linkedin-delivery retain` in the same install
  channel. The [caller tests](https://github.com/jbaruch/nanoclaw-admin/blob/08824c8f2440112778e28bc46108af04650dde31/tests/test_list_pending_emails.py)
  cover that lookup and failure behavior. The pinned candidate documents the
  contract for review. This rule does not make that candidate installed.
- For Email Surface invoking the same-channel Socials LinkedIn retention helper, preserve the actual exit or timeout, the helper's bounded allowlisted failure stage and reason, and a fixed repair action. Preserve any verified OS errno.
- The helper may format these facts before they enter cross-skill logs. Never copy an arbitrary error line containing or potentially embedding private notification data. If the helper produces no recognized diagnostic, report that detail as unavailable, retain the exact failure status and name the repair action. Do not infer a cause.
- A terminal helper failure stays non-zero and visible. Report retention as degraded and withhold only affected candidates, without suppressing unrelated mail. Tests must cover timeout, unknown output, refusing to log private inputs and preserving unrelated mail.
- All other commands retain their exit code and safely redacted error output.

## Scope

- Shell scripts in `scripts/`
- TypeScript and Python utilities the host agent invokes
- IPC handlers and outer-boundary process contracts that fall under `coding-policy: error-handling`'s carve-out still need the literal `outer-boundary-process-contract` grep token + comment
