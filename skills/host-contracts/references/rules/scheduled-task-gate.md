# Scheduled Task Declaration Fields

These fields implement the scheduled-task gate. They do not authorize model omission or waive a required precheck.

- Declare `cadence` and `agentModel` in cadence `SKILL.md` frontmatter. When a precheck is required, declare `script` there using a skill-relative path.
- A registry row may have `script=null` when no precheck is required.
- When the gate permits model omission, persist the resolved model in `agent_model` with `agent_model_implicit=1` and `agent_model_approved=0`.

## Work Inboxes preconditions

The new submission route is unavailable until the producer is deployed and verified.

1. Core verifies the registered configured Main Work Inboxes cadence, completed precheck and exact live post-Gmail occurrence and attempt. Preserve its existing model and schedule.
2. Gate submission deterministically on a pending Trips queue generation. Deduplicate by mailbox, native thread and generation. Persist the accepted job ID under the Admin state lock.
3. Admit only the fixed read-only Navan workflow as a dedicated one-shot with explicit model and schedule. No arbitrary prompt, URL, target, schedule or additional polling cadence. The notification reader allows only the existing itinerary path. The Trips index read has that authority only under `skills/host-contracts/references/browser-profile-storage.md` Work Inboxes Navan Trips read. Any other index or search needs separately reviewed Host authority and an enforced adapter.
4. Apply the Asynchronous browser workers contract in `skills/host-contracts/references/browser-profile-storage.md` to admission and private result consumption. An individual itinerary read cannot settle the queue.

Every other scheduled caller remains outside this exception.
