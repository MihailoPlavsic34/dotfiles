<!-- lean-ctx -->
<!-- lean-ctx-claude-v11 -->
## LeanCTX (lean-ctx) — Context Gateway for AI Systems (Replace mode)

Native Grep/Glob are denied by policy. Prefer `ctx_*` MCP tools for project work:
- `ctx_read` for task-relevant exploration (cached structural views)
- `ctx_shell` for shell commands (command-specific output shaping)
- `ctx_search` instead of Grep/rg (compact results)
- `ctx_tree` instead of ls/find (compact directory maps)
- `ctx_glob` instead of Glob (file pattern matching)
- Project edits: `ctx_read(mode="anchored")` → `ctx_patch` (line+hash anchors; `op=create` for new files).

Native `Read` is reserved for the edit gate (read-before-write) only.
For exploration, orientation, and code understanding: ALWAYS use `ctx_read`.
Claude auto memory (`~/.claude/projects/<slug>/memory/` — MEMORY.md and topic
files) uses native Read/Edit internally; do NOT call MCP `resources/read` with
file:// URIs (lean-ctx resources are `lean-ctx://context/*` only). Native Delete is fine.

Read modes: anchored (edit), full (verbatim), map (overview), signatures (API), diff (post-edit), lines:N-M (range), auto.
Details live in the `lean-ctx` skill (loads on demand — keep this file lean).
<!-- /lean-ctx -->

<!-- lean-ctx-solution -->
SOLUTION EFFICIENCY: stop at first level that applies:
skip (YAGNI) → reuse codebase → stdlib → native platform → installed dep → one-line → minimum code.
Never skip: validation, security, error handling.
<!-- /lean-ctx-solution -->

When lean-ctx refuses anything, or a task needs commands that are not allowlisted, read ~/guides/lean-ctx.md first.

## Code style

### Comments live at the top, and are short

A comment belongs at the top of a **file, class or function**. Not scattered through the body,
not above individual statements, not narrating a block.

Each one says, in one to three lines:

- what the thing does,
- what goes in and what comes out,
- any **IO** it performs — database, network, filesystem, clock, randomness.

Nothing else. Delete the rest. A comment explaining *how* the next line works means the line
needs a better name, not a comment above it.

**The one exception**: a non-obvious constraint that will be re-broken if it is not written
down — a silent platform trap, a required ordering, a workaround for a specific bug. One
sentence, at the top, and only when the code genuinely cannot say it. Length is never evidence
that something was thought about.

### IO and data transformation stay separate

A function either touches the outside world or it computes. Never both.

Read the inputs, hand them to pure functions, write the results back. The pure functions are
the ones worth testing and the ones that stay correct under change; the IO stays thin enough to
read at a glance. A transformation buried inside a database call cannot be tested without a
database, and that is how untested logic happens.
