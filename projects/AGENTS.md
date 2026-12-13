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
| `~/guides/lean-ctx.md` | asking the user after lean-ctx refused a command, path or edit |

A guide is the short form; each names the full source to read when a case isn't covered.

Always, guide or not: never commit `*.tfstate*`, secrets or emails; never delete a local state file
without asking; run gitleaks on staged changes before every commit.

## Work tracking and skills

- Backlog, specs and tickets live in each repo's GitHub Issues (`gh issue …`, repo from
  `git remote`). Labels: `bug`, `enhancement`, `spec`, `needs-triage`, `needs-info`,
  `ready-for-agent`, `ready-for-human`, `wontfix`; create a missing one with `gh label create`.
- The dotfiles repo (`~`) is public, so its backlog stays local and untracked:
  `~/projects/.scratch/dotfiles/<feature>/spec.md` and `issues/NN-<slug>.md`.
- Skills in `~/projects/.skills/` (linked into `~/.claude/skills/` by `bootstrap.sh`; other agents
  can read the `SKILL.md` files directly): `grill-me`, `to-spec`, `to-tickets`, `implement`,
  `diagnose` (bugs: cause before fix), `tdd` (the verify loop, pointing to the `principle-*` and
  `verify-recipe` skills), `spec-review` (diff against the ticket), `arena` (two attempts,
  rubric-scored), `interrogate` (adversarial review, proven findings only), `triage`, `handoff`,
  `unslop` (prose rules), `fleet`.
- Before writing a commit message, issue, PR body or any doc, load the `unslop` skill (it also
  loads by itself as a rule whenever a `.md` file is opened).

## Shell: lean-ctx and AWS

- Every shell command runs through lean-ctx, `aws`, `terragrunt` and `tofu` included; adapt the
  command to its rules (`~/guides/lean-ctx.md`). When it refuses anything (a command, a path, an
  edit), stop and ask the user; reaching the same result another way is off limits.
- Read-only AWS and Terraform subcommands are allowlisted; anything else raises a lean-ctx
  approval dialog. The dialog does not replace asking: applies, imports, state moves, destroys and
  AWS writes still need the user's go-ahead in chat first, after they have seen the full plan.
- Ask before any call that returns secret values (`secretsmanager get-secret-value`,
  `ssm get-parameter --with-decryption`).
