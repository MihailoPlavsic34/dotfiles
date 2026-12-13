---
name: tdd
description: The verify loop for any change whose behavior can be checked. Pick or write the check first, see it fail for the right reason, make the smallest change, see it pass on the real thing, and report the evidence. Use when fixing a bug, building a ticket, or when the user asks for tests or proof.
---

# Verify loop

The loop is here; the reasoning lives in small skills. Read each one (path under
`~/projects/.skills/`) when its step comes up, not before.

| Step | Read |
|---|---|
| Splitting the work into units | `principle-sequence-verifiable-units/SKILL.md` |
| Writing, changing or keeping a test | `principle-test-behavior-not-implementation/SKILL.md` |
| Deciding what counts as proof | `principle-prove-it-works/SKILL.md` |
| The repo has no `docs/agents/verify.md`, or it is out of date | `verify-recipe/SKILL.md` |
| Something is broken and the cause isn't known yet | the `diagnose` skill, before this loop |

## The loop, per unit

1. **Pick the check**, narrowest first: an existing test near the code, the repo's
   `docs/agents/verify.md`, a new focused test, or a scripted check (command plus expected output).
   It goes through a public interface (a seam). When no spec or ticket agreed the seams, name the
   check and what it catches and misses, and confirm it with the user before writing a new test.
   Terraform/Terragrunt: the plan diff is the check before the apply; a clean re-plan and a read of
   the live resource are the check after. Scripts: the dry run, then a real run on a throwaway
   fixture compared to recorded expectations.
2. **See it fail** for the reason you expect. If it passes, or fails for another reason, fix the
   check first.
3. **Make the smallest change** that should turn it green.
4. **See it pass**, then run the nearby checks the change could break.
5. **Commit the unit** when the user wants commits. Then the next unit.

## Report

- The check that failed before, and how it failed.
- The check that passed after, and what else you ran.
- If there was no failing-before check: why, and what you used instead.
- What only a real run can show (a 12-hour restore, a production-only path), marked unverified.

From pstack by Lauren Tan (tdd; MIT). See `../NOTICE.md`.
