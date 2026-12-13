---
name: principle-prove-it-works
description: Apply after completing any task, before saying it is done. Verify against the real artifact (run the feature, read the actual value or resource, inspect the diff), not a proxy, a self-report or "it compiles".
---

# Prove it works

Verify every output by checking the real thing directly: run the feature, read the actual value,
inspect the diff. Proxies (file mtimes, self-reports, cached output, "it compiles", "apply
succeeded") do not count. For infra, the proof is a read of the live resource or a clean re-plan,
not the apply log.

When a check fails, suspect the observation method before the system: wrong profile, region, cwd,
stale cache, an unset variable.

Script the check when you can. A command that reruns the comparison beats a one-time look. Show
its output to the user, and commit it only when the trail must be auditable later.

From pstack by Lauren Tan (MIT). See `../NOTICE.md`.
