# When lean-ctx refuses something

Read this when lean-ctx blocks a command, refuses a path, or withholds an edit. No `paths:`
frontmatter on purpose: it is not tied to files, so Claude Code must not load it on every session.

A refusal is deliberate and final for this agent. The config (`~/.config/lean-ctx/config.toml`)
belongs to the user: ask them, and let them allow or deny. Reaching the same result another way
counts as getting around it: another tool (`sed -i`, `printf >>`, a native edit), copying instead
of `install`, a `$VAR` or wrapper script as the command name, an interpreter `-c` one-liner, or a
subagent.

## What to ask for

Batch the asks: list every command the task will need in one message, so the user answers once.

**A one-time run in their own terminal**, with the exact command. Not `! <command>`: that goes
through the same gate. Use it for anything that changes the system or runs rarely:
- installing software: `install`, `apt`, `sudo`, `curl … | sh`, `chsh`, `snap`
- deleting outside a project, or rewriting git history
- anything that reads or writes credentials (`aws configure`, `gh auth`, key files)
- one-off migrations

**`lean-ctx allow <cmd>`**, only for read-only or project-confined tools run repeatedly: linters,
scanners (`gitleaks`), build and test runners, `tofu`. The allowlist is per command, not per
subcommand (allowing `tofu` allows `tofu apply`); say so when asking. Applies and destroys still
need the user's explicit go-ahead. If unsure, ask for a one-time run: an allowlist entry is permanent.

**`lean-ctx allow-path <file-or-dir>`** for a protected path. It accepts single files, so ask for
the one file (e.g. `~/.gitignore`), never `~` or a dot dir with credentials (`~/.ssh`, `~/.aws`).

## Limits worth not rediscovering

- `cwd` must be inside a project; `~` itself and `/mnt/c/...` are refused. For the dotfiles repo
  at `~`, use `git -C ~ …` from a project cwd.
- Write commands literally: a variable expanding to a command name is refused, and so are
  `source`, `eval` and `$(…)` at command position.
- Inline interpreter code (`python3 -c`) is refused: write a script file in the scratchpad.
- `find -exec` is refused: use `find … -print0 | xargs -0 …`.
- A refused pipeline runs **none** of its segments.
- Shells don't load `~/.zshrc.local`, so `TF_VAR_*` values from it are unset; pass `-input=false`
  so tofu fails fast instead of waiting at a prompt.
