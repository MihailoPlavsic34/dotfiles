# ~/projects — workspace instructions for agents

Root of all local projects, grouped as `platform/`, `apps/`, `labs/`, `oss/`, `archive/`
(index: `projects.txt`). Rules here apply to every repo below; a repo's own `AGENTS.md` adds to
them and wins on conflict.

## Guides: read only the one the task needs

This file holds only what applies to every task. Topic rules live in `guides/`; read a guide
before you start work it covers, and not otherwise. (Claude Code loads them by itself when a
matching file is opened, through symlinks in `~/.claude/rules/`; the `paths:` frontmatter says which.)

| Guide | Read before |
|---|---|
| `guides/terraform.md` | writing or reviewing Terraform/OpenTofu/Terragrunt (`*.tf`, `*.hcl`, `*.tfvars`), and any commit touching infra |
| `guides/lean-ctx.md` | asking the user after lean-ctx refused a command, path or edit |

A guide is the short form; each names the full source to read when a case isn't covered.

Always, guide or not: never commit `*.tfstate*`, secrets or emails; never delete a local state file
without asking; run gitleaks on staged changes before every commit.

## Shell: lean-ctx and AWS

- Shell commands run through lean-ctx. When it refuses anything (a command, a path, an edit), stop,
  read `guides/lean-ctx.md`, and ask the user; reaching the same result another way is off limits.
- Run `aws` through native Bash only: the per-action allow/ask rules in `~/.claude/settings.json`
  gate that tool and `ctx_shell` would skip them. Ask before any call that returns secret values
  (`secretsmanager get-secret-value`, `ssm get-parameter --with-decryption`).
