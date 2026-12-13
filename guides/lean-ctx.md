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

**Ask up front.** When a task's commands are known before starting (a plan-apply cycle, a
release, a migration), name each one that is not allowlisted at the start, with the narrowest
entry for each (`"terragrunt show *"`), and ask the user to allow it for the session or add it
permanently to `shell_allowlist_extra`. Don't discover them one dialog at a time.

Every ask carries the exact command for the user to paste into a separate terminal, e.g.:

    lean-ctx allow 'terragrunt show *' && lean-ctx restart

`allow` takes scoped entries and the change applies without reconnecting the MCP server.

**A one-time run in their own terminal**, with the exact command. Not `! <command>`: that goes
through the same gate. Use it for anything that changes the system or runs rarely:
- installing software: `install`, `apt`, `sudo`, `curl … | sh`, `chsh`, `snap`
- deleting outside a project, or rewriting git history
- anything that reads or writes credentials (`aws configure`, `gh auth`, key files)
- one-off migrations

**An allowlist entry in `shell_allowlist_extra`**, only for read-only or project-confined commands
run repeatedly. Entries can be scoped: `"aws s3 ls *"` allows that subcommand with any arguments,
a bare `"aws"` allows every subcommand. Propose the narrowest entry; the user edits the config.
If unsure, ask for a one-time run: an allowlist entry is permanent.

**`lean-ctx allow-path <file-or-dir>`** for a protected path. It accepts single files, so ask for
the one file (e.g. `~/.gitignore`), never `~` or a dot dir with credentials (`~/.ssh`, `~/.aws`).
Directory scans (`ctx_search`, `ctx_glob`, `ctx_tree`) are refused on broad dirs such as
`~/.config/nvim` even when single-file reads there work: ask for
`lean-ctx allow-path <that dir>` instead of listing it another way (`git ls-files`, `ls`).

## Approval dialog

`shell_approval = "ask"` is on: an unlisted command (not a hard-blocked pattern) opens a dialog
for the user. It is an extra gate, not consent: applies, destroys and AWS writes still need the
user's go-ahead in chat first. For a program with scoped entries (aws, terragrunt, tofu) the
dialog offers only "Allow once" and "Deny", so a repeated read-only command needs a permanent entry.

## AWS and Terraform

- Write the command in allowlist order: subcommand first, flags after
  (`aws s3 ls s3://bucket --profile x`, not `aws --profile x s3 ls …`), and no `VAR=value` prefix.
- Plans: in the unit dir run `terragrunt plan -input=false -out=tfplan`, then
  `terragrunt show -no-color tfplan > plan.txt` (the plan lives in `.terragrunt-cache`, so not
  `tofu show`) and read `plan.txt` in full with `ctx_read`. Compressed shell output drops lines;
  the file does not. Apply exactly that `tfplan`. Both files are git-ignored.
- Secrets such as `owner_email` live in the unit's git-ignored `secrets.auto.tfvars`, never inline,
  so they stay out of lean-ctx's command log.

## Limits worth not rediscovering

- `cwd` must be inside a project; `~` itself and `/mnt/c/...` are refused. For the dotfiles repo
  at `~`, use `git -C ~ …` from a project cwd.
- Write commands literally: a variable expanding to a command name is refused, and so are
  `source`, `eval` and `$(…)` at command position.
- Inline interpreter code (`python3 -c`) is refused: write a script file in the scratchpad.
- `find -exec` is refused: use `find … -print0 | xargs -0 …`.
- A refused pipeline runs **none** of its segments.
- Pass `-input=false` to plans so a missing variable fails fast instead of waiting at a prompt.
