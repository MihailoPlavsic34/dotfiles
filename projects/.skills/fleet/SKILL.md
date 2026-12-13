---
name: fleet
description: Kick off a parallel fleet of background Claude Code sessions on one shared task list, picking the cheapest model and effort that fits each task, then open agent view to watch them. Use when the user wants several agents working at once ("fan this out", "run these in parallel", "spin up a fleet", "/fleet"), or names 2+ independent pieces of work in one request. Not for a single task — one session is cheaper and better.
---

# fleet — dispatch a parallel agent fleet

Turn one goal into N independent background sessions sharing one task list, then hand the
user `claude agents` to drive. The user watches; you do not babysit.

## Step 0 — preflight (fail loudly, do not improvise)

```bash
command -v claude >/dev/null || { echo "claude not on PATH"; exit 1; }
claude --help | grep -qE '(^|\s)--bg\b' || echo "WARN: --bg not in help; check 'claude agents --help'"
git rev-parse --is-inside-work-tree >/dev/null 2>&1 || echo "WARN: not a git repo — no worktree isolation"
```

If `claude` is blocked by the **lean-ctx shell allowlist** (`[BLOCKED — DO NOT RETRY] 'claude' is
not in the shell allowlist`), stop and tell the user to run `lean-ctx allow claude`. Do not
reroute through `ctx_execute` — same policy. Do not edit their lean-ctx config yourself.

Read `claude --help` and `claude agents --help` **once** and use the flags they actually print.
The flags below are the documented shape, not a guarantee for every version. If a flag is
absent, drop it and say so rather than guessing a replacement.

## Step 1 — decompose, and refuse to fan out when you shouldn't

Write the task list first, as plain text, before dispatching anything.

Fan out **only** when tasks are genuinely independent — different files, no shared schema or
interface decision pending. Otherwise do the blocking task first, alone, and fan out after.

Hard rules:
- **Never give two sessions the same file.** Concurrent edits overwrite.
- **Cap at 3 by default**, 5 absolute max. More agents cause merge conflicts, not throughput.
  Parallel fleets burn plan limits fast; say so if the user asks for more.
- If one task gates the others (schema, API contract, shared type), that one runs **first and
  alone**. Announce the two phases instead of dispatching all at once.
- A task too vague to accept-test is not ready to dispatch. Sharpen it or ask.

Each task gets: a one-line goal, the files it owns, and its done condition.

## Step 2 — shared task list

Generate one ID and use it everywhere:

```bash
FLEET_ID="fleet-$(date +%Y%m%d-%H%M%S)"
```

Make it stick for every future session in this project (`.claude/settings.local.json` is
local-only and should be gitignored — check, and add it if not):

```bash
mkdir -p .claude
touch .claude/settings.local.json
[ -s .claude/settings.local.json ] || echo '{}' > .claude/settings.local.json
jq --arg id "$FLEET_ID" '.env.CLAUDE_CODE_TASK_LIST_ID = $id' \
  .claude/settings.local.json > /tmp/fleet-settings.json \
  && jq empty /tmp/fleet-settings.json \
  && mv /tmp/fleet-settings.json .claude/settings.local.json
```

Also pass it inline on every dispatch (Step 4) so the fleet shares the list **immediately** —
the settings file only takes effect for sessions started after it is written. Tell the user
their current lead session joins the list on its next start.

## Step 3 — pick model and effort per task

Available on this machine: `claude-opus-5-5`, `claude-sonnet-5-5`, `claude-haiku-5-5`,
`claude-fable-5-2`, `claude-fable-5-1`, `claude-sonnet-5`, `claude-haiku-4-5-20251001`.
Use exact IDs, never a date suffix you invented.

| Task shape | Model | Effort |
|---|---|---|
| Architecture, cross-cutting refactor, hard debugging, security review, "why is this broken" | `claude-opus-5-5` | `high` |
| Well-scoped implementation against a clear spec; tests; agentic coding | `claude-sonnet-5-5` | `medium` |
| Mechanical/bulk: renames, codemods, doc sweeps, dep bumps, log triage, boilerplate | `claude-haiku-5-5` | `low` |
| The single hardest long-horizon task that must not be redone | `claude-fable-5-2` | `high` |

Grounding — these are not arbitrary:
- **Opus 5.5 effort defaults to `medium`**, one level below Opus 5's `high`. Set it explicitly
  or you silently get less than you think.
- **Sonnet 5.5's effort levels were recalibrated.** `medium` for agentic coding and multistep
  tool use, `low` for chat. Note: this machine's `~/.claude/settings.json` pins
  `claude-sonnet-5-5` to `effortLevel: low` globally — pass `--effort medium` per dispatch to
  override it for implementation work, or the fleet underperforms.
- **Haiku 5.5 effort defaults to `medium`** — drop to `low` for genuinely mechanical work.
- **Fable 5.2 is the most capable and the most expensive** (~2x Opus 5.5 per token). Thinking is
  always on; start at `high`, since gains above it are uneven. Run at most one.
- `low` effort is the right default for simple or subagent-shaped tasks: fewer, more
  consolidated tool calls and less preamble.

Default the whole fleet one tier down from your instinct. Reach for Opus on the task where
being wrong is expensive, not on all of them.

## Step 4 — dispatch

One task per session. Model and effort per task, not one setting for the fleet.

```bash
CLAUDE_CODE_TASK_LIST_ID="$FLEET_ID" \
  claude --bg --model claude-sonnet-5-5 --effort medium \
  "TASK: <one-line goal>
   OWN ONLY: <exact files/dirs this session may edit>
   DONE WHEN: <accept test, ideally a command that exits 0>
   DO NOT: touch any file outside OWN ONLY; if you need a change there, add a task to the
   shared list and stop."
```

Put the ownership boundary and the done condition **in the prompt**. A dispatched session has
its own context window and loads CLAUDE.md, MCP servers and skills fresh — it does not inherit
this conversation, so anything it needs must be written into the prompt.

Dispatched sessions move into their own git worktree under `.claude/worktrees/` before editing
(unless `worktree.bgIsolation` is `"none"`). Confirm that is on before dispatching anything
destructive; without it, concurrent agents share a working tree.

## Step 5 — hand off, then stop

Print the fleet table (task, model, effort, owned files), then tell the user:

```
claude agents        # one row per session
s:blocked            # filter to only what needs you
Space                # peek without attaching
Enter                # attach
Alt+1..9             # jump to session N
Ctrl+X               # stop (again within 2s to delete)
```

`preferredNotifChannel: "terminal_bell"` rings on `agent_needs_input` / `agent_completed`.
Inside tmux, the `pane-notify` plugin turns that into a per-window badge (yellow = waiting).

Then **stop**. Do not poll, do not loop, do not re-dispatch on your own. The user drives the
view. Report only what you dispatched and how to watch it.

## Cleanup

```bash
claude daemon status
claude stop <id>     # one session
claude rm <id>       # remove its row
```

Leaving a fleet running unattended risks wasted work more than it saves time. Say so once if
the user walks away mid-fleet.
