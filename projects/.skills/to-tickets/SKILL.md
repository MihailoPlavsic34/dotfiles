---
name: to-tickets
description: Break a spec, plan or the current conversation into small end-to-end tickets, each listing the tickets that block it, and file them in the repo's tracker.
disable-model-invocation: true
---

Where tickets go: the "Work tracking" section of `~/projects/AGENTS.md`.

## Process

1. **Context.** Work from the conversation. If the user passed a spec (issue number, URL or path),
   read its body and comments.
2. **Code.** Read what the work touches. Look for a prefactor that makes the rest easy, and put it
   first.
3. **Slice.** Each ticket is a tracer bullet: a narrow change through every layer it needs
   (config, code, infra, docs, checks) that can be verified on its own and fits one fresh session.
   In `platform/infra`, keep a ticket inside one account's units where possible, so it maps to one
   Atlantis project. List each ticket's blockers; a ticket without blockers can start now.
   A wide mechanical change (a rename across many call sites) is the exception. Do it as
   expand, migrate in batches, contract: add the new form next to the old, move callers over in
   batches (one ticket each, blocked by the expand), then delete the old form in a ticket blocked
   by every batch.
4. **Check with the user.** Show a numbered list: title, blocked by, what it delivers. Ask whether
   the size is right, the blockers are real, and anything should merge or split. Repeat until they
   approve.
5. **File** the tickets in dependency order (blockers first), so each can reference real ids.
   Label them `ready-for-agent`. Don't edit or close the parent.

## Filing on GitHub (gh 2.45: no `--blocked-by`, so use the API)

```
gh issue create --title "<title>" --body-file <file> --label ready-for-agent
gh api repos/<owner>/<repo>/issues/<n> --jq .id                         # database id
gh api -X POST repos/<owner>/<repo>/issues/<child>/dependencies/blocked_by -F issue_id=<blocker-db-id>
gh api -X POST repos/<owner>/<repo>/issues/<parent>/sub_issues -F sub_issue_id=<child-db-id>
```

If an API call fails, put `Blocked by: #n, #m` or `Part of #p` at the top of the body instead.

## Templates

GitHub issue:
```markdown
Part of #<spec> (when there is one)

## What to build
The behavior this ticket makes work, from the user's point of view.

## Acceptance criteria
- [ ] Checkable criterion, with the command or check that proves it

## Blocked by
#n, or "None, can start now". Leave out when native links were set.
```

Local file `issues/NN-<slug>.md`, numbered from 01 in dependency order, one ticket per file:
```markdown
# NN: <title>
Status: ready-for-agent
Blocked by: NN, NN (or "none")

## What to build
## Acceptance criteria
- [ ] ...
```

No file paths or code in tickets, except a prototype snippet that states a decision exactly.

Adapted from mattpocock/skills (MIT). See `../NOTICE.md`.
