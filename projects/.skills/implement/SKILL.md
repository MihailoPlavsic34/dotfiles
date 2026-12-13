---
name: implement
description: Build one ticket or spec from the repo's tracker, verify each unit with the tdd loop, commit on a branch, then review.
disable-model-invocation: true
---

1. **Load the work.** Fetch the ticket the user named (and its spec, if it has one) from the
   tracker in `~/projects/AGENTS.md`. State its title and acceptance criteria. If the reference is
   ambiguous, or a blocker is still open, ask.
2. **Branch.** On the default branch, create `<issue-number>-<slug>` (local tickets:
   `dotfiles-<NN>-<slug>`). Never commit the ticket to the default branch directly.
3. **Bug tickets: find the cause first** with the `diagnose` skill. Its saved repro becomes the
   first failing check.
4. **Build in units** with the `tdd` skill: each acceptance criterion gets a check that fails
   first and passes after. Read the guides the work touches first (`guides/terraform.md` for infra).
5. **Commit each green unit.** Message: what changed and why, then `Refs #<n>`.
6. **Review on two axes, reported separately.** `/code-review` for bugs, then the `spec-review`
   skill against the ticket. Fix what either finds, commit on top, and rerun `spec-review`.
7. **Report** the `tdd` evidence, the `spec-review` table, the commits, and what is left. Push,
   open a PR (`Closes #<n>`) or run an apply only after the user says so.

Adapted from mattpocock/skills (MIT). See `../NOTICE.md`.
