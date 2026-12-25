---
alwaysApply: false
applyTo: "** — when authoring, changing or reviewing a skill, contract or code that drives or reads a web page"
---

# Page Intent

## Express Intent

- A skill or contract names what to read or do, the account to confirm and the boundary to keep.
- It never requires exact page text, label strings, text-based selectors or regexes over page copy. Sites change wording.
- The agent finds the matching content by meaning.

## Boundaries Stay Binding

- Origin, read-only, no state-changing action and account check hold as stated intent, for example "confirm the signed-in account is the owner's".
- When the page clearly does not match the intent (wrong account, wrong site, a prompt to change state), stop and report what was seen. Never guess, click through or continue.
- Different wording of the same thing is a match, not a stop.

## Code That Needs a Handle

- Prefer URL paths, ARIA roles and structural attributes over visible copy.
- When a handle is missing or ambiguous, fail loudly with a diagnostic naming the handle and what was found. Never fall back silently or return empty data.
- Never match page copy to decide a safety boundary. Use origin, URL path and structure.

## Existing Code

- Reviewing or touching a page reader, replace text matching with intent or a structural handle in the same change.
- Leave structural handles, such as URL path allowlists, as they are.
