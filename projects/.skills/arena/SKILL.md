---
name: arena
description: Build a non-trivial artifact twice in parallel along different approaches, score both against a rubric fixed up front, keep the better one as the base and graft in the best of the other. Use for /arena, or when one attempt would lock in the wrong shape.
disable-model-invocation: true
---

# Arena

Two attempts beat one when the shape of the answer is the hard part (a module's interface, a
policy layout, a script's UX). Each run costs real money, so it stays small.

## Budget

- **Two candidates** by default: you write one, one subagent writes the other. A third only when
  the user asks for it.
- Subagents run on `sonnet` (Agent tool `model: "sonnet"`), never a costlier model than your own.
- No separate judge. You score; when the scores are within one point, ask the user to pick.

## 1. Frame

1. State the artifact.
2. Write the **rubric**: 3 to 6 concrete criteria you can grade 0 to 2 (e.g. "no cross-account
   access", "plan shows no replacements", "a new account needs one config entry"). Show it to the
   user before fanning out. Candidates don't see it; they see only the task.
3. Give each candidate a **different approach** in one sentence (e.g. "one module per account" vs
   "one shared module with a map"). Two runs of the same model with the same prompt tend to converge,
   so the approach is what makes the comparison worth paying for.

## 2. Fan out

Spawn the subagent with `isolation: "worktree"` (outside git: its own `/tmp/arena-<slug>/b/`) and
`run_in_background: true`. Give it the task, its approach, the files to read, and ask for the
artifact plus a short rationale: alternatives considered and rejected. It runs no apply, no push and
no AWS write call. Write your own candidate in the meantime, in your own branch or directory.

## 3. Score and pick

Read both end to end. Score each criterion for each candidate, with a line of evidence each. Pick
as the base the one a future maintainer can extend most easily without breaking invariants; on a
tie, the smaller interface.

## 4. Graft

Walk the other candidate once for the one or two things worth porting, and fold each in by hand so
the result stays coherent. If both converged on one shape, say so and skip grafting. If they
diverged wildly, the frame was underspecified: reframe and rerun, don't average.

## 5. Verify

Verify the result like any other output (`principle-prove-it-works`): tests, plan, real run.

## Output

The artifact, the rubric with both scores, the base and why, each graft and its source, what was
rejected and why.

Adapted from pstack arena by Lauren Tan (MIT): fewer runners, one vendor, no cross-judge. See `../NOTICE.md`.
