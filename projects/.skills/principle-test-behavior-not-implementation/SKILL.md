---
name: principle-test-behavior-not-implementation
description: Apply when you write, change or keep a test. Assert what the code's users can observe, so the test fails when that behavior breaks and keeps passing when only the internals change.
disable-model-invocation: true
---

# Test behavior, not implementation

A test is a claim about what users of the code can observe through its interface: return values,
errors, state they can read back, and effects on outside systems. Private helpers, internal call
order and intermediate data are implementation.

Judge each test against two imagined edits:

- **Break the behavior** (a wrong value, a skipped or doubled effect). If the test still passes, it
  proves nothing. The usual causes are a loose assertion, an expected value computed by the code
  under test, and an assertion on data the test built itself.
- **Change the internals** and keep every observable result. If the test fails, it is pinned to
  the implementation.

Keep a test that catches the first edit and survives the second. Rewrite or delete the rest. Drive
the code through its public interface with a concrete input, and derive the expected value from
the requirement. What an external service receives is behavior; a call to an internal helper is
not. Pair "this never happens" with a case where it does happen. Assert the error type callers
branch on, not the message.

Prefer no new test over a bad one: a test that mostly tests mocks, depends on timing or global
state, needs heavy infrastructure for a small fix, or would be deleted right after. Never edit a
test to match a wrong implementation, and never weaken an assertion unless the intended behavior
changed and you say why.

From pstack by Lauren Tan (MIT). See `../NOTICE.md`.
