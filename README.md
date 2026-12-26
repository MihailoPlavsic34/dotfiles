# dotfiles (branch `linux`)

My Linux workstation: zsh, tmux, nvim, ghostty and starship config, plus a bootstrap script that
rebuilds the whole setup on a fresh Ubuntu 24.04 machine. The repo is checked out **directly in
`~`**. Its `.gitignore` ignores everything and then allowlists what is tracked.

## New machine

You need git and a sudo user. No SSH key is needed up front, because this repo is public and
bootstrap logs `gh` in for you.

```sh
sudo apt-get install -y git
cd ~
git init -b linux
git remote add origin https://github.com/MihailoPlavsic34/dotfiles.git
git fetch origin linux
git checkout -f linux        # overwrites the default ~/.bashrc etc. with tracked files
./bootstrap.sh
```

`bootstrap.sh` is safe to re-run, and a second run changes nothing. It does the following:

1. Installs the apt packages in `setup/apt.txt`.
2. Installs the tools pinned in `setup/versions.env`: nvim, starship, fzf, OpenTofu, AWS CLI,
   gitleaks, Go, uv, sops, age, kubectl, kubectx,
   kubens, kubelogin, talosctl, helm, flux and lean-ctx. Each one is sha256-verified, unpacked
   into `~/.local/opt/<tool>-<version>` and linked into `~/.local/bin`.
3. Installs nvm and Node, the tmux plugins (tpm) and the nvim plugins (packer).
4. Sets zsh as the login shell.
5. Runs `gh auth login`, which can create and upload an SSH key, and switches this repo's remote
   to SSH.
6. Runs `~/projects/bin/clone-projects` (repos listed in `~/projects/projects.txt`) and
   `~/projects/bin/aws-config-sync`, if present. After the AWS login, `~/projects/bin/kubectl-login`
   sets up `kubectl` for the homelab.

**Upgrading a tool:** change its `_URL` and `_SHA256` together in `versions.env`, then re-run
bootstrap. The old version stays in `~/.local/opt` until you delete it.

## What is tracked

| Path | What |
|---|---|
| `.zshrc` | shell config |
| `.config/nvim/` | nvim config (packer) |
| `.config/tmux/tmux.conf` | tmux config |
| `.config/ghostty/config` | terminal config |
| `.config/starship.toml` | prompt config |
| `bin/` | `tmux-sessionizer`, `setup-tmux-session` (on PATH through `.zshrc`) |
| `bootstrap.sh`, `setup/` | machine setup |
| `projects/AGENTS.md`, `projects/CLAUDE.md` | workspace-wide instructions for AI agents |
| `projects/projects.txt`, `projects/bin/` | project list and helper scripts |
| `projects/.skills/` | shared agent skills |
| `.claude/CLAUDE.md` | global Claude Code instructions |

**Never tracked:** `~/.zshrc.local` (machine-local values such as the AWS SSO settings for
`awslogin`; template in `setup/zshrc.local.example`), `~/.aws`, `~/.ssh`, `.git-credentials`,
`*.tfstate*`, `*.tfvars`, `.env`.

## AWS login

`awslogin [profile]` reads the `AWS_SSO_*` values from `~/.zshrc.local`. If they're missing, it
adds the `[sso-session me]` and `[profile org-admin]` sections to `~/.aws/config`. It then opens
the IAM Identity Center login (browser + MFA) and exports `AWS_PROFILE`. The credentials are
short-lived, and nothing is copied or pasted. `awslogout` ends the session.
This repo is public. The pre-commit config runs gitleaks on every commit; enable it with
`pre-commit install`.

`~/.aws/config` follows `platform/infra` by itself: git hooks in that repo run `aws-config-sync` after
a commit, pull or checkout. It only touches its own marked block.

## kubectl

`kc` picks a cluster and `kx` a namespace. The context `homelab` signs in with Google through the
browser; `kubectl-login` sets it up. It needs the AWS login and Tailscale with the lab's route:
`sudo tailscale up --accept-routes`. How it works, and the way in when it is broken:
`platform/homelab/docs/kubectl-login.md`.

## Tracking a new file

Anchor every pattern with a leading `/`, or it also matches deeper in the tree. To track a file
in a subdirectory, un-ignore the directory, re-ignore its contents, then un-ignore the file:

```gitignore
!/.config/foo/
/.config/foo/*
!/.config/foo/config
```

Check it with `git check-ignore -v <path>`. Output means the file is still ignored.
