---
name: grill-me
description: Interview the user relentlessly about a plan, design or idea until both sides share one understanding. Use when the user asks to be grilled or to stress-test a plan, and from triage or to-spec when a request is too vague to act on.
---

Interview the user until you reach a shared understanding. Treat the plan as a **design tree**:
every decision branches into the decisions that depend on it.

Work in **rounds**. The **frontier** is every decision whose prerequisites are settled: the
questions you can ask now without guessing at answers you haven't heard. Ask the whole frontier in
one round, numbered, each with your recommended answer, then wait.

```
**Q1. <title>.** <question; options if there are several>
Recommended: <answer>

**Q2. <title>.** ...
```

Word each question so "yes" accepts your recommendation. A question that depends on another open
question in the same round belongs to a later round. After each round, recompute the frontier.

Facts are your job. Look them up yourself (files, `git`, read-only `aws`/`gh` calls) instead of
asking. Use a subagent only for a wide search the user has agreed to. Decisions are the user's:
put each one to them.

You are done when the frontier is empty: every branch visited, every fact looked up, nothing
assumed. Summarise the decisions, and act only after the user confirms the summary.

Adapted from mattpocock/skills (MIT). See `../NOTICE.md`.
