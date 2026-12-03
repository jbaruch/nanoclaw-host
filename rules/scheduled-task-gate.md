---
alwaysApply: false
applyTo: "**/* — when creating or reviewing scheduled tasks, including cadence skills, scheduled_tasks rows and one-shots"
---

# Scheduled Task Model and Pre-Gate

## Task Declarations

- Require an explicit, non-empty model for every scheduled task, including ad-hoc tasks and one-shots. Never rely on the tier's default model.
- Declare the schedule explicitly as applicable. Cadence `SKILL.md` frontmatter declares `cadence` and `agentModel`. Scheduling requests and `scheduled_tasks` rows declare `agent_model`.
- Declare `script` when a precheck is required, using a skill-relative path in cadence frontmatter. A registry row may have `script=null` when no precheck is required.
- This gate does not relax any explicit requirements for ad-hoc work or idempotency.

## Precheck and Source Coverage

- Require a precheck when a concrete, cheaply available signal can reliably skip a meaningful share of runs without losing required coverage. Apply `coding-policy: script-delegation`'s Precheck Gating contract, including its requirement for tasks where most runs are no-ops and its output and wake semantics.
- An unconditional wake does not qualify as a precheck. Consult Jev wherever the wake decision needs judgment.
- When reading the source and verifying coverage is the scheduled work, direct model-led coverage is normal and needs no separate owner approval. A complete empty read fulfills coverage and is not a no-op. Distinguish it from a failed or partial read, which does not establish coverage.
- When replacing a source cadence, retire any overlapping reader before activating the replacement. Verify after deployment that exactly one cadence owns the source.

## Policy Review

- Block on a missing explicit model or applicable schedule declaration. Before blocking on a missing precheck, identify the concrete signal available to the task, explain why it is cheap and why skipping on it preserves coverage, and show that it can skip a meaningful share of runs.
- Verify that each required precheck script exists and makes the wake decision. Do not merge or insert a task until the applicable requirements are met.
