# ~/projects — workspace instructions for agents

Root of all local projects. Rules here apply to every repo below; a repo's own `AGENTS.md` adds to
them and wins on conflict. Layout, project index and infra conventions: see the sections added as
the workspace migration lands (`projects.yaml`, `platform/infra`).

## Terraform / OpenTofu: state never goes into git, tfvars do (without secrets)

`*.tfstate*` files stay local only: state holds passwords, keys and certs in plain text. Every
repo's `.gitignore` covers them; before any commit or push, check with `git check-ignore -v`.
Never delete a local state file without asking: it may be the only record of live resources. New
infra uses the remote S3 backend, so this applies to legacy local state.

`*.tfvars` **are committed** (regions, names, sizes, account layout), so CI can run the same
config later. They must never contain secrets. Secrets go in `TF_VAR_*` env vars (from
`~/.zshrc.local`, later CI secrets), or a `secrets.auto.tfvars` that stays gitignored, or SOPS.
Personal data (emails) is treated like a secret. Run gitleaks on staged changes before every commit.

## Shell commands and the lean-ctx allowlist

Shell commands run through lean-ctx, which blocks any command not on its allowlist
(`shell_allowlist_extra` in `~/.config/lean-ctx/config.toml`). A block is deliberate. Never edit
that config yourself, and never get a blocked command done another way: no copying instead of
`install`, no `$VAR` or wrapper script as the command name, no interpreter `-c` one-liners, no
subagent.

This covers **anything lean-ctx refuses or withholds**: blocked commands, refused paths, and
withheld edits (e.g. a `ctx_patch` answered with "content withheld"). Stop and ask the user, who
allows or denies it. Never redo the same change with another tool (`sed -i`, `printf >>`, a native
edit) to get past the refusal.

When a command is blocked, pick one of two asks. Batch them: list every command the task will
need in one message, so the user answers once.

**Ask for a one-time run in a separate terminal.** Give the exact command for the user to run
outside the agent. Do not suggest `! <command>`: it runs through the same lean-ctx gate and is
refused too. Use this for anything that changes the system or runs rarely:
- installing software: `install`, `apt`, `sudo`, `curl … | sh`, `chsh`, `snap`
- deleting outside a project, or rewriting git history
- anything that reads or writes credentials (`aws configure`, `gh auth`, key files)
- one-off migrations

**Ask to allowlist** with `lean-ctx allow <cmd>`: only for tools that are read-only or confined
to the project, and that will be run repeatedly. Examples: linters, scanners (`gitleaks`), build
and test runners, `tofu`. The allowlist is per command, not per subcommand, so allowlisting `tofu`
also allows `tofu apply`. Say so when asking. Every `apply` or destroy still needs the user's
explicit go-ahead.

If unsure, ask for a one-time run. An allowlist entry is permanent.

### AWS CLI

`aws` is on the lean-ctx allowlist so the CLI can run at all. The real guard is the per-action
rules in `~/.claude/settings.json`: a short list of read-only `Bash(aws <tool> <action> *)`
allows, plus `ask` for every other `aws` call. Those rules only gate the native Bash tool, so
**always run `aws` through native Bash, never through `ctx_shell`**, which would skip them.
Don't call read actions that return secret values (`secretsmanager get-secret-value`,
`ssm get-parameter --with-decryption`) without asking first.

### Other lean-ctx limits worth not rediscovering

- `cwd` must be inside a project. `~` itself and `/mnt/c/...` are refused. For home-dir git
  repos, use `git -C ~ …` from a project cwd.
- Write commands literally. A variable expanding to a command name is refused.
- Inline interpreter code (`python3 -c`) is refused. Write a script file in the session
  scratchpad, then run it.
- A refused pipeline runs **none** of its segments. Check for side effects before assuming a
  partial run.
