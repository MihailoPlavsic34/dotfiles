---
name: diagnose
description: Find the root cause of a bug from runtime evidence before fixing it. Reproduce it yourself, narrow it down by ruling hypotheses out, then hand the confirmed cause to the tdd loop. Use when something is broken, fails, errors, or behaves differently than expected.
---

# Diagnose

Every shipped line traces to runtime evidence. A change that "might help" is a hypothesis, not a
fix, and it doesn't ship.

1. **Reproduce it yourself**, on the same surface the bug appeared on (the CLI, the plan, the
   deployed resource), using the repo's `docs/agents/verify.md` when there is one. Ask the user only
   after driving it as far as you can, and say exactly what you can't reach. If it won't fire,
   narrow the conditions, synthesize the trigger, or add logging until it does. Save the repro
   command: it becomes the failing check.
2. **List the hypotheses.** Seed them from the failing path in the code and its recent history
   (`git log -p`, `git blame` on the lines involved).
3. **Rule them out.** Each pass, run the check that eliminates the most remaining hypotheses.
   When state is unclear, add logging or print the real values and read them as the code runs.
   Don't guess. Suspect the observation first (profile, region, cwd, cache, unset variable).
4. **Confirm the mechanism** with runtime evidence: you can say what happens, where and why, and a
   run shows it.
5. **Revert anything a refuted hypothesis motivated.** Only the smallest change the evidence
   justifies goes forward.
6. **Fix with the `tdd` skill.** The saved repro is the check that fails first. Commit it before
   the fix, so the history shows the failure, then the fix.

## Report

What was broken, the root cause, the fix, and the repro output before and after, verbatim.

From pstack by Lauren Tan (bug-fix playbook; MIT). See `../NOTICE.md`.
