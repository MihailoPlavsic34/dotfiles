---
name: spec-review
description: Check a branch's changes against the ticket or spec that asked for them, criterion by criterion, with a command as proof for every finding. Use as the last step of implement, or when the user asks whether a branch does what its issue asked.
---

# Spec review

Answers one question: does this diff do what the ticket asked, nothing missing and nothing extra?
Bugs and code style are `/code-review`'s job; keep the two reports separate so one can't hide the other.

1. **Pin the diff.** `git diff --merge-base <base>` plus untracked files, and `git log <base>..HEAD`.
   Fail here if the ref doesn't resolve or the diff is empty.
2. **Find the spec.** The issue referenced in the commits (`Refs #n`), else the one the user names,
   else its local file. Read its acceptance criteria and its parent spec's out-of-scope list. No
   spec: say so and stop.
3. **Check each criterion** and mark it:
   - **met**: name the check that proves it and show its output (rerun it, don't quote memory),
   - **missing** or **partial**: what is absent,
   - **wrong**: the command whose output disagrees with the criterion, and the output.
4. **Look for scope creep**: behavior in the diff that no criterion asked for, quoting the hunk.
5. **Keep only proven findings.** A "wrong" without a command that shows it is dropped, as is any
   risk that needs a future change to matter. Say how many you dropped.

## Report

```
Criterion: <quote> | met / missing / partial / wrong | <check and its output>
Scope creep: <hunk> (not asked for by any criterion)
Dropped: <n> unproven
```

Then one line: criteria met out of total, and the worst gap.

Two-axis split from mattpocock/skills code-review; proof-by-run rule from pstack interrogate by
Lauren Tan (both MIT). See `../NOTICE.md`.
