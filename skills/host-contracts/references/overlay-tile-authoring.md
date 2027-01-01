# Overlay Tile Authoring

Per-chat overlay tiles layer on the trust-tier baseline via `containerConfig.additionalTiles` (see `jbaruch/nanoclaw#305`). Authoring contract for overlay skills, scripts, and rules.

## Cadence frontmatter is mandatory

- Apply `rules/scheduled-task-gate.md` for model declarations and pre-gate review.
- Declare `cadence` and `agentModel` in `SKILL.md`. Declare a skill-relative `script` when the scheduled task gate requires a precheck.
- The registry can materialize a cadence with `script=null`. Registration is not policy approval.
- Validator surface lives in `jbaruch/nanoclaw` at `src/cadence-registry.ts`
- Nonrecurring overlay skills omit cadence frontmatter. One-shot task requests follow the scheduled task rule.

## One cadence per SKILL.md

- Each cadence declaration materialises one `scheduled_tasks` row per eligible chat loading the skill.
- Declare `cadence_scope: main` alongside `cadence` when scheduled work requires registered Main's identity or data. Omit the field for per-chat work. Scope applies to scheduling only.
- Second cadence axis = second skill directory
- A docstring claim of "runs daily at 04:00" without a frontmatter entry does NOT qualify as scheduled

## Cadence cap must not equal a cron-interval multiple

- Applies to any cadence precheck (overlay or baseline-tier) that gates on a filesystem cursor cap
- The cap (`CADENCE` in the precheck) MUST NOT equal an exact integer multiple of the skill's cron period
- The cursor stamps at run completion, not fire time, so a multiple near-misses: on a weekly cron a 168h cap leaves every same-time fire ~167.8h old and skips forever; on a daily cron an N-day-multiple cap slips the run by a whole period
- Set the cap strictly below the intended multiple with slack for run latency and DST — weekly caps 24h under (`6d` for weekly, `13d` for biweekly); daily caps a half-period under (`36h` for every-other-day, `60h` for every-third-day)
- Author-time gate is a per-skill `near_miss` regression test: a cursor stamped a few minutes under the cron interval MUST still wake
- Runtime net: `detectCadenceCapRace` in `jbaruch/nanoclaw` `src/cadence-registry.ts` warns at rebuild when a cap divides the cron interval evenly — it warns, never skips, so a raced cap still registers

## Reader-without-writer is a release blocker

- A skill that reads `/workspace/state/<other-skill>/<file>.json` cannot ship before the writer is merged in its owning repo
- Narrow exception for ladder-fallback degraded mode. Preconditions (all required):
  1. Skill explicitly falls through to a self-owned source on missing or stale reads
  2. Open issue in the writer's owning repo tracks the missing writer with a deep link from the reader skill's docstring
  3. Reader's tests cover the degraded path AND the live path
- "Out of scope: follow-up host PR" in a PR body does NOT qualify

## Live-runtime verification before shipped

- Post-deploy probe runs against the deployed database: `SELECT * FROM scheduled_tasks WHERE id LIKE 'cadence-registry::%::tessl__<skill-name>'` returns at least one row per cadence-declared skill
- Live handshake against every external MCP or API surface in the skill's data plane
- Mocked unit tests do NOT substitute for live handshake
- Both gates clear before posting "shipped"

## Cross-skill subprocess composition

- A skill invoking another skill's workflow or precheck uses subprocess + `{wake_agent, data}` JSON contract
- Calling skill resolves the called skill at runtime via the plugin mount path `/home/node/.claude/skills/tessl__<skill-name>/`, with a dev-clone fallback for unit tests
- Composition lives in the calling precheck script, not duplicated across SKILL.md prose

Narrow exception for shared library imports within one plugin. Preconditions (all required):
1. Library ships with its callers in the same plugin and resolves through the installed skill mount, with a dev-clone fallback for unit tests.
2. Importing the module executes no workflow, request or state write. Callers invoke explicit library functions.
3. Library owns no cadence, cursor, receipt or persistent state and invokes no other skill's workflow or precheck. Static policy, read-only context and existing approved bounded-classification transport may be shared.
4. Source workflows retain their existing action permissions and own delivery, browser operations and state writes. The import grants no additional authority.

Every other cross-skill workflow invocation follows the subprocess contract above.
