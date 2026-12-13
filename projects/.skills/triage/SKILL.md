---
name: triage
description: Walk the repo's issues through triage states, verify claims, and write agent briefs for the ones ready to build.
disable-model-invocation: true
---

# Triage

Labels and tracker: the "Work tracking" section of `~/projects/AGENTS.md`. Every issue carries one
category (`bug` or `enhancement`) and one state:

- `needs-triage`: not evaluated yet
- `needs-info`: waiting on the reporter
- `ready-for-agent`: fully specified, an agent can build it unattended
- `ready-for-human`: needs a person (judgment, credentials, console-only steps, design calls)
- `wontfix`: closed without action

New issues start at `needs-triage` and move to one of the others. `needs-info` returns to
`needs-triage` when the reporter answers. The user can override any time; flag a transition that
looks odd before making it. Every comment you post starts with `> Written by an AI agent during triage.`

## "What needs attention?"

List open issues across the user's repos (`gh search issues --owner <login> --state open`, login
from `gh api user --jq .login`), plus the dotfiles backlog files. Three buckets, oldest first:
unlabeled, `needs-triage`, and `needs-info` with a reply since the last triage note. One line each,
with counts. Let the user pick.

## Triage one issue

1. **Gather.** Read the body, comments and labels, and any earlier triage notes (don't re-ask what
   they settled). Search the code for an existing implementation of the request and say where you
   looked.
2. **Recommend** a category and state with reasons and a short summary of the relevant code. Wait.
3. **Verify the claim.** Reproduce a bug from its steps; check that a PR does what it says. Report:
   confirmed (with the code path), failed, or not enough detail.
4. **Grill** with the `grill-me` skill if the request is too vague to build.
5. **Apply the outcome:**
   - `ready-for-agent`: post an agent brief (below).
   - `ready-for-human`: the same brief, plus why an agent can't do it.
   - `needs-info`: post notes: what is established, and specific questions still open.
   - `wontfix`: comment why (already built: point to it), then close.

A quick override ("move #42 to ready-for-agent") skips grilling: confirm the label change and any
comment, then do it, and ask whether they want a brief.

## Agent brief

Durable over precise: the code will move before an agent picks this up. Describe behavior and
interfaces, not files or line numbers.

```markdown
## Agent brief
**Category:** bug | enhancement
**Summary:** one line

**Now:** what happens today.
**Wanted:** what should happen, including edge cases and errors.
**Interfaces:** types, config shapes, commands or resources that change.

**Acceptance criteria**
- [ ] independently checkable, with the check that proves it

**Out of scope**
- what must not change
```

Adapted from mattpocock/skills (MIT). See `../NOTICE.md`.
