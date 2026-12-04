---
alwaysApply: false
applyTo: "**/* — when creating or reviewing scheduled tasks, including cadence skills, scheduled_tasks rows and one-shots"
---

# Scheduled Task Model and Pre-Gate

## Task Declarations

- Persist an explicit, non-empty `agent_model` for every newly admitted scheduled task, including ad-hoc tasks and one-shots. Bind it before persistence rather than leaving it to a runtime default. This requirement does not rewrite historical rows.
- Declare the schedule explicitly as applicable. Cadence `SKILL.md` frontmatter declares `cadence` and `agentModel`. An ordinary `schedule_task` request supplies `agentModel` when an authorized caller selects a model. Existing Admin reminders, monitors, watcher registrations, and resumable continuations that do not select a model may omit it. The Host resolves and persists the destination's effective scheduled model at admission.
- An existing Trusted, non-main cross-folder handoff to a registered destination is prompt-only. Omit both `agentModel` and `script`. The Host binds the destination's scheduled model and preserves the source's Trusted handoff provenance. Reachability, capability, confirmation, and egress gates still apply. Scheduling grants no approval for a cross-chat side effect.
- A Host-bound model is implicit (`agent_model_implicit=1`) and not owner-approved (`agent_model_approved=0`). New exact owner approval cards for scheduling must include the explicit model in the action presented for approval. An already-issued model-less card may only use the existing exact-card verification and replay path, without gaining model approval or rewriting the original card.
- Declare `script` when a precheck is required, using a skill-relative path in cadence frontmatter. A registry row may have `script=null` when no precheck is required.
- This gate does not relax any explicit requirements for ad-hoc work or idempotency.

## Precheck and Source Coverage

- Require a precheck when most runs are no-ops, as required by `coding-policy: script-delegation`, or when a concrete, cheap signal can reliably skip a meaningful share of runs without losing coverage. Follow the shared contract for precheck output and wake decisions.
- An unconditional wake does not qualify as a precheck. Consult Jev wherever the wake decision needs judgment.
- When reading the source and verifying coverage is the scheduled work, direct model-led coverage is normal and needs no separate owner approval. A complete empty read fulfills coverage and is not a no-op. Distinguish it from a failed or partial read, which does not establish coverage.
- When replacing a source cadence, retire any overlapping reader before activating the replacement. Verify after deployment that exactly one cadence owns the source.

## Policy Review

- Block on a missing persisted model at new admission, a missing explicit model where the caller must declare one, or a missing applicable schedule declaration. Do not block an existing model-less request described above solely because it leaves model selection to the Host. Before blocking on a missing precheck, show either that most runs do no scheduled work, or name the concrete cheap signal and explain how it can skip a meaningful share of runs without losing coverage. A verified empty source pass is scheduled work.
- Verify that each required precheck script exists and makes the wake decision. Do not merge or insert a task until the applicable requirements are met.
