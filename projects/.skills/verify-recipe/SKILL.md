---
name: verify-recipe
description: Write or update a repo's docs/agents/verify.md, the scripted way to drive the real thing (app, CLI, infra) and capture proof. Use when a repo has none and verifying took discovery, or when the recipe no longer matches the code.
disable-model-invocation: true
---

# Verify recipe

`docs/agents/verify.md` lets the next agent prove behavior without rediscovering how. Write it for
an agent reading it cold, mid-task. Answer from the code first; ask the user only what you can't
observe (credentials, which account, which device).

## Sections

Real commands from this repo, no placeholders:

- **Launch.** How to start or reach the thing, and how to tell it is ready (a log line, a prompt,
  a plan that finishes). Ready means usable, not merely running.
- **Doctor.** One read-only check that the target is the right one and healthy: version, account
  (`aws sts get-caller-identity`), profile, port. Run it first, and again after anything surprising.
- **Drive.** How to exercise each user-facing feature the way a user does: CLI invocations with
  real arguments, HTTP calls, a plan for a unit. Stable handles over positions.
- **Evidence.** What to capture (output, resulting state, side effects such as files or resources)
  and where it stays. A dry run proves only what it actually skips; observe that.
- **Cleanup.** Remove what the run created, never by process name. Evidence survives cleanup.
- **Features.** One line per user-facing feature: how to reach it, and the observable end state that
  proves it works.

## Before committing it

Run it end to end once: launch, doctor, drive one feature, capture evidence, clean up, confirm the
evidence still exists. A recipe that was never executed is a draft. When the code changes a
feature, update its line in the same commit.

Condensed from pstack's create-verification-skill and maintain-verification-skill by Lauren Tan
(MIT). See `../NOTICE.md`.
