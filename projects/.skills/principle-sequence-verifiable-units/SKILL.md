---
name: principle-sequence-verifiable-units
description: Apply to multi-step work (sweeps, migrations, runs of similar edits) and to how commits stack. Break work into small units that each end in a checkable state, check each before the next, and order delivery so the sequence proves itself.
disable-model-invocation: true
---

# Sequence work into verifiable units

Order work as small units that each end in a state you can check. Don't start the next unit until
the current one is green.

In a sweep, migration or run of similar edits, each unit is a bracket: known-good state, one
change, run the check, continue. Run the per-unit check even when a tool made the edits.

Deliver in the order that proves the work: the failing check first, then the fix; the removal
before the reshape; the baseline before the change. Each commit stands on its own. In
`platform/infra`, one unit is one unit directory: plan, apply with go-ahead, re-plan clean.

From pstack by Lauren Tan (MIT). See `../NOTICE.md`.
