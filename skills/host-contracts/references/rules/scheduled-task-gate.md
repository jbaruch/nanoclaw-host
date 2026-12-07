# Scheduled Task Declaration Fields

These fields implement the scheduled-task gate. They do not authorize model omission or waive a required precheck.

- Declare `cadence` and `agentModel` in cadence `SKILL.md` frontmatter. When a precheck is required, declare `script` there using a skill-relative path.
- A registry row may have `script=null` when no precheck is required.
- When the gate permits model omission, persist the resolved model in `agent_model` with `agent_model_implicit=1` and `agent_model_approved=0`.
