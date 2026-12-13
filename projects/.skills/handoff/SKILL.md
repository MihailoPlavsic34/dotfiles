---
name: handoff
description: Compact the current conversation into a handoff document for a fresh agent to pick up.
argument-hint: "What will the next session be used for?"
disable-model-invocation: true
---

Write a handoff document so a fresh agent can continue this work. Save it as
`/tmp/handoff-<repo>-<YYYYMMDD-HHMM>.md`, outside every repo, and print the path at the end.
Use `/tmp` because lean-ctx can read it; the agent scratch folders under `~/.claude` are closed to it.

If the user passed arguments, they describe what the next session will focus on. Shape the
document around that.

Sections, in order:

1. **Written at** the date and time. Then a warning: every claim was true at that time. Check any
   state (branches, uncommitted files, PRs, issues, cloud resources) before acting on it.
2. **Goal.** What the user wants, in their words where you can.
3. **Done.** What changed, as pointers: commit hashes, issue and PR URLs, file paths. Link
   specs, issues, commits and diffs. Don't copy their content.
4. **Open.** What is left, and what is blocked on whom (a command only the user can run, a
   decision they still owe).
5. **Decisions and constraints.** What the user decided or ruled out, so the next agent neither
   asks again nor undoes it.
6. **Read first.** The guides (`~/projects/guides/*.md`), repo docs and skills the next agent needs.

Leave out secrets, emails, account ids and anything from `~/.zshrc.local`. Write a placeholder
instead (`<owner email>`).

Adapted from mattpocock/skills (MIT). See `../NOTICE.md`.
