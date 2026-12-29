# Post-Merge Publish Watch

## A merge is not a ship

Merging a plugin-repo PR does not publish it. Registry publication is a separate gate.

- Ship a plugin repo through `coding-policy` `Skill(skill: "release")`, invoked BEFORE the merge.
- For every Tessl publication, including a merge outside the release skill, follow “Before the merge — Tessl registry baseline” in the installed coding-policy release skill’s `references/PUBLICATION.md`. Preserve the version or verified `unpublished` result for confirmation. A failed baseline stops the merge.
- Never hand-roll a `gh run list` watch in place of the contract (`coding-policy: script-as-black-box`).
- Pass `--repo` on every `gh` invocation (`nanoclaw-host: repo-chain`).
- Watch the resolved publish run for the merged revision through successful completion. For ACR, verify the immutable release for that revision and retrieve the artifact at the bumped version under the coding-policy release contract.
- While publishing to Tessl, independently confirm its successful publish run, registry version advance and moderation clearance. Keep these checks through the transition in `skills/host-contracts/references/rules/host-conventions.md`.
- Confirm the installed copy against the published content through the promotion workflow before reporting delivery. For container plugins this includes a fresh worker in the target chat and slot.

## Pass the workflow FILE, never its display name

- Pass `publish.yml` as `skills/release/resolve-publish-run.sh`'s `<workflow>` argument:

  ```bash
  skills/release/resolve-publish-run.sh jbaruch <plugin-repo> "$merge_sha" publish.yml
  ```

- Never pass a display name.
- Confirm the filename on a repo outside the `nanoclaw*` set with `gh workflow list --repo jbaruch/<repo> --json name,path`.

## An unresolved run is never a passed one

On a non-zero exit from `skills/release/resolve-publish-run.sh`:

- Fix the identifier.
- Re-run the resolver.
- Never read that exit as "nothing to publish".
- Resume publication and installed-copy checks only after resolving the run.
