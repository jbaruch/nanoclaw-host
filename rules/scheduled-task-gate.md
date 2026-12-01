---
alwaysApply: false
applyTo: "**/* — when creating or reviewing scheduled tasks, including cadence skills, scheduled_tasks rows and one-shots"
---

# Scheduled Task Model and Pre-Gate

## Task Declarations

- Apply when creating or reviewing scheduled tasks, including cadence skills, `scheduled_tasks` rows and one-shots.
- Require an explicit, non-empty model for every task; never rely on the tier's default model.
- Cadence `SKILL.md` frontmatter declares `agentModel` and a skill-relative precheck `script` alongside `cadence`, except for the reviewed source passes below.
- Scheduling requests and `scheduled_tasks` rows declare `agent_model` and a precheck `script`. Only a registry row generated from a cadence covered by the reviewed source pass exception may have `script=null`.

## Wake Decision

- Follow `coding-policy: script-delegation`'s Precheck Gating contract for the precheck output and wake decision.
- Consult Jev wherever the wake decision needs judgment.
- An unconditional wake does not qualify as a pre-gate.

## Policy Review

- Flag a missing explicit model or required precheck as blocking, including in PRs adding cadence skills.
- Do not merge or insert a task until its model and precheck requirements are met.
- Verify that each required precheck script exists and makes the wake decision.


## Reviewed Model-Driven Source Passes

Narrow exception for reviewed model-driven source cadences. A cadence skill may omit its precheck only when all of the following hold:

1. Coding Policy’s Precheck Gating does not apply. Keep a precheck when most runs are no-ops. A source pass can qualify when reading the source and verifying coverage is itself the scheduled work, including on a complete empty result. Owner approval does not waive Coding Policy.
2. The owner explicitly approved this named cadence without a separate precheck in the associated change review. Record that approval with the change, along with the interval and explicit model.
3. The model pass itself reads the source and distinguishes a complete empty result from a failed or partial read.
4. The replacement retires any overlapping reader before activation. Verify that exactly one cadence owns the source after deployment.

This exception applies only to the approved cadence skill. It does not waive the explicit model requirement or waive prechecks for other tasks.
