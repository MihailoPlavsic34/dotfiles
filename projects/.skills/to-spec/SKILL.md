---
name: to-spec
description: Turn the current conversation into a spec and file it in the repo's tracker. No interview, only synthesis of what was already discussed.
disable-model-invocation: true
---

Write a spec from what the conversation and the code already say. Don't interview the user; if a
gap is too big to fill, stop and suggest `/grill-me` first.

Where it goes: the "Work tracking" section of `~/projects/AGENTS.md` (GitHub Issues, or local
files for the dotfiles repo).

## Process

1. Read the code the spec touches, if you haven't, and the repo's `AGENTS.md` and docs. Use their
   names for things.
2. Decide how each part will be verified (see the `tdd` skill): existing tests, the repo's
   `docs/agents/verify.md`, a plan diff, a scripted check. Prefer few checks at high level. Confirm
   them with the user.
3. Write the spec with the template below and file it with labels `spec` and `ready-for-agent`.
   Print the URL or path.

## Template

```markdown
## Problem
The problem, from the user's point of view.

## Solution
The solution, from the user's point of view.

## User stories
1. As <actor>, I want <capability>, so that <benefit>.
(As many as it takes to cover the behavior, edge cases and failure modes.)

## Decisions
Modules built or changed, their interfaces, config and schema shapes, account and region
placement, cost. No file paths or code: they go stale. A snippet from a prototype is fine when it
states a decision more precisely than prose (a schema, a state machine); trim it to that part.

## Verification
How each part is proven, and the prior art in the repo to copy.

## Out of scope
What this spec does not cover.

## Notes
```

Adapted from mattpocock/skills (MIT). See `../NOTICE.md`.
