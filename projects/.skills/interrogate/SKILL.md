---
name: interrogate
description: Adversarial review. Try to break a change or design along assigned angles; only findings proven by a run survive. Reports, doesn't fix. Use for /interrogate, "challenge this", "tear this apart", "find blind spots".
disable-model-invocation: true
---

# Interrogate

Adversaries try to break a change or a design. A finding survives only when a run proves it.
Report the findings; don't apply fixes.

## Budget

- **Two adversaries** by default, as background subagents on `sonnet` (Agent tool
  `model: "sonnet"`), each with `isolation: "worktree"`. `--solo`: no subagents, you run the
  angles yourself in sequence. A third adversary only when the user asks.
- One vendor means the adversaries share blind spots, so give each a **different angle** instead.

## Frame

Scope: what the user names, else the branch diff from its merge base. State the intent in your
own words from the user's message, the commits and the ticket; ask when it is unclear.

Pick two angles that fit the change, for example:
- **Inputs and failure paths**: edge values, empty and huge inputs, partial failures, retries,
  interrupted runs, wrong cwd or profile.
- **State and blast radius**: what else the change touches, ordering, idempotency, drift,
  cross-account reach, cost, what a destroy or rerun would do.
- **Security**: secrets in output or git, permissions wider than needed, injection.

## Brief for each adversary

> Break this change along <angle>. Intent: <intent>. Prove each finding with a run against the
> real code: a failing test, a repro script, a plan, or command output that shows the wrong
> behavior. Keep repros in your worktree. Read-only on anything shared: no apply, no push, no AWS
> write calls, no deleting outside your worktree. Report each finding as title, exact command,
> output, and the output the intent requires. Leave out anything you did not run, including style,
> naming and risks that need a future change to matter. No findings is a valid result.

## Verify

Rerun each finding's command yourself. Keep it when the output shows the failure and the failure
breaks the intent. Drop the rest. Merge findings that share a root cause.

## Output

- **Intent**: your restatement.
- **Findings**: per verified finding, the command, its output, how it breaks the intent, and which
  angle found it. "No verified findings" when none survive.
- **Dropped**: per adversary, how many findings were dropped and why.

Adapted from pstack interrogate by Lauren Tan (MIT): fewer adversaries, one vendor, angles in place
of model diversity. See `../NOTICE.md`.
