---
name: tdd
description: The verify loop for any change whose behavior can be checked. Pick or write the check first, see it fail for the right reason, make the smallest change, see it pass on the real thing, and report the evidence. Use when fixing a bug, building a ticket, or when the user asks for tests or proof.
---

# Verify loop

Prove behavior on the real artifact, one small unit at a time. "It compiles", a self-report or a
cached result is not proof.

## The loop

Split the work into units that each end in a state you can check. For each unit:

1. **Pick the check.** The narrowest executable check that shows the behavior. In order:
   an existing test near the code; the repo's `docs/agents/verify.md` recipe; a new focused test;
   a scripted check (command plus the expected output). Examples in this workspace:
   - Terraform/Terragrunt: a plan whose diff is exactly the intended change; after the apply, a
     re-plan that says "No changes", plus a direct read of the real resource (`aws … describe/head`).
   - Scripts: the dry run, then a real run on a throwaway fixture, compared to recorded expectations
     (checksums, listings).
2. **See it fail.** Run the check before the change. It must fail for the reason you expect. If it
   passes, or fails for another reason, fix the check first.
3. **Make the smallest change** that should turn it green. Keep nearby contracts intact.
4. **See it pass**, then run the nearby checks the change could break.
5. **Commit the unit** when the user wants commits, then start the next unit.

When a check fails in a way you didn't expect, suspect the observation first: wrong profile,
region, cwd, stale cache or an unset variable.

## When not to write a test

Prefer no new test over a bad one. A test is bad when it mostly tests mocks, copies the current
implementation, depends on timing or global state, needs heavy infrastructure for a small fix, or
would be deleted right after. Use the closest scripted check instead and say so. Infra changes
usually have no unit test: the plan and the post-apply read are the check.

Never edit a test to match a wrong implementation, and never weaken an assertion unless the
intended behavior changed and you say why.

## The repo's verify recipe

When you had to work out how to verify in a repo that has no `docs/agents/verify.md`, offer to write
one so the next agent can loop without rediscovering it. Five short sections, with real commands
from this repo:
- **Launch:** how to start or reach the thing, and how to tell it is ready.
- **Doctor:** one read-only check that the target is the right one and healthy (version, account,
  profile, port).
- **Drive:** how to exercise each user-facing feature the way a user does.
- **Evidence:** what to capture (output, state, side effects) and where it is kept.
- **Cleanup:** remove what the run created, never by process name, and keep the evidence.

Run the recipe end to end once before committing it. An unexecuted recipe is a draft.

## Report

- The check that failed before, and how it failed.
- The check that passed after, and what else you ran.
- If there was no failing-before check, why, and what you used instead.
- Anything only a real run can show (a 12-hour restore, a production-only path), named as unverified.

Based on pstack by Lauren Tan (tdd, prove-it-works, sequence-verifiable-units,
create-verification-skill; MIT). See `../NOTICE.md`.
