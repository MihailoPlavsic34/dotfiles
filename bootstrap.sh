#!/usr/bin/env bash
# Sets up an Ubuntu 24.04 machine from this dotfiles repo checked out in ~. Safe to re-run: every
# step checks before acting. In: setup/apt.txt, setup/versions.env.
# IO: sudo apt, network downloads (sha256-verified), writes ~/.local, ~/.nvm, ~/.tmux, nvim's
# plugin dir, ~/go/bin, ~/.claude, ~/.claude.json, login shell; runs gh auth and ~/projects/bin/*
# interactively when needed.
set -euo pipefail

OPT="$HOME/.local/opt"
BIN="$HOME/.local/bin"
# shellcheck source-path=SCRIPTDIR source=setup/versions.env
source "$HOME/setup/versions.env"

log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }

# Shows which process holds apt's lock and offers to stop it when it is Ubuntu's background updater.
# Never stops it while dpkg runs: that can leave packages half installed. The updater ignores a
# normal stop while it calculates, hence kill -9. IO: sudo fuser and kill, reads the terminal.
release_apt_lock() {
    local pid cmd answer
    pid=$(sudo fuser /var/lib/dpkg/lock-frontend 2>/dev/null | awk '{print $1}') || true
    [[ -n $pid ]] || return 0
    cmd=$(ps -o args= -p "$pid") || return 0
    log "apt is locked by pid $pid, running for $(ps -o etime= -p "$pid" | tr -d ' '): $cmd"
    if [[ $cmd == *unattended-upgrade* && -t 0 ]] && ! pgrep -x dpkg >/dev/null; then
        read -rp "It is not installing anything right now. Stop it? [Y/n] " answer
        if [[ $answer != [nN]* ]] && ! pgrep -x dpkg >/dev/null; then
            sudo kill -9 "$pid" || true
            return 0
        fi
    fi
    log "waiting up to 10 minutes for it to finish"
}

# Installs the packages from setup/apt.txt that are not installed yet.
install_apt() {
    local wanted missing=()
    mapfile -t wanted < <(grep -v -E '^\s*(#|$)' "$HOME/setup/apt.txt")
    for p in "${wanted[@]}"; do dpkg -s "$p" >/dev/null 2>&1 || missing+=("$p"); done
    [[ ${#missing[@]} -eq 0 ]] && return
    log "apt: ${missing[*]}"
    release_apt_lock
    sudo apt-get update -qq
    sudo apt-get -o DPkg::Lock::Timeout=600 install -y -qq "${missing[@]}"
}

# Downloads url ($1) to file ($3); fails unless its sha256 equals $2.
fetch_verified() {
    curl -fsSL --retry 3 -o "$3" "$1"
    echo "$2  $3" | sha256sum -c --quiet -
}

# Unpacks a pinned artifact into ~/.local/opt/<name>-<version> once, then links the given
# binaries (paths relative to the unpacked dir) into ~/.local/bin.
# In: name version url sha256 bin_path...
install_tool() {
    local name=$1 version=$2 url=$3 sha=$4
    shift 4
    local dest="$OPT/$name-$version"
    if [[ ! -d $dest ]]; then
        log "$name $version"
        local tmp file
        tmp=$(mktemp -d)
        file="$tmp/${url##*/}"
        fetch_verified "$url" "$sha" "$file"
        rm -rf "$dest.partial" && mkdir -p "$dest.partial"
        case $file in
        *.tar.gz) tar -xzf "$file" -C "$dest.partial" ;;
        *.zip) unzip -q "$file" -d "$dest.partial" ;;
        *) install -m 0755 "$file" "$dest.partial/$name" ;;
        esac
        mv "$dest.partial" "$dest"
        rm -rf "$tmp"
    fi
    mkdir -p "$BIN"
    for rel in "$@"; do ln -sfn "$dest/$rel" "$BIN/${rel##*/}"; done
}

# AWS CLI ships its own installer; it goes to ~/.local/opt/aws-cli with links in ~/.local/bin.
install_awscli() {
    if "$BIN/aws" --version 2>/dev/null | grep -q "aws-cli/$AWSCLI_VERSION "; then return; fi
    log "aws-cli $AWSCLI_VERSION"
    local tmp
    tmp=$(mktemp -d)
    fetch_verified "$AWSCLI_URL" "$AWSCLI_SHA256" "$tmp/awscli.zip"
    unzip -q "$tmp/awscli.zip" -d "$tmp"
    "$tmp/aws/install" -i "$OPT/aws-cli" -b "$BIN" --update >/dev/null
    rm -rf "$tmp"
}

# Default OpenTofu/Terragrunt versions for tenv (repos override them with version files).
# tenv verifies each download against the upstream checksums and signatures.
install_tf_defaults() {
    "$BIN/tenv" tofu install "$TOFU_VERSION" >/dev/null
    "$BIN/tenv" tofu use "$TOFU_VERSION" >/dev/null
    "$BIN/tenv" tg install "$TERRAGRUNT_VERSION" >/dev/null
    "$BIN/tenv" tg use "$TERRAGRUNT_VERSION" >/dev/null
}

install_tools() {
    install_tool nvim "$NVIM_VERSION" "$NVIM_URL" "$NVIM_SHA256" nvim-linux-x86_64/bin/nvim
    install_tool starship "$STARSHIP_VERSION" "$STARSHIP_URL" "$STARSHIP_SHA256" starship
    install_tool fzf "$FZF_VERSION" "$FZF_URL" "$FZF_SHA256" fzf
    install_tool tenv "$TENV_VERSION" "$TENV_URL" "$TENV_SHA256" tenv tofu terragrunt
    install_tf_defaults
    install_tool gitleaks "$GITLEAKS_VERSION" "$GITLEAKS_URL" "$GITLEAKS_SHA256" gitleaks
    install_tool go "$GO_VERSION" "$GO_URL" "$GO_SHA256" go/bin/go go/bin/gofmt
    install_tool uv "$UV_VERSION" "$UV_URL" "$UV_SHA256" \
        uv-x86_64-unknown-linux-gnu/uv uv-x86_64-unknown-linux-gnu/uvx
    install_tool sops "$SOPS_VERSION" "$SOPS_URL" "$SOPS_SHA256" sops
    install_tool age "$AGE_VERSION" "$AGE_URL" "$AGE_SHA256" age/age age/age-keygen
    install_tool kubectl "$KUBECTL_VERSION" "$KUBECTL_URL" "$KUBECTL_SHA256" kubectl
    install_tool helm "$HELM_VERSION" "$HELM_URL" "$HELM_SHA256" linux-amd64/helm
    install_tool flux "$FLUX_VERSION" "$FLUX_URL" "$FLUX_SHA256" flux
    install_tool kubectx "$KUBECTX_VERSION" "$KUBECTX_URL" "$KUBECTX_SHA256" kubectx
    install_tool kubens "$KUBECTX_VERSION" "$KUBENS_URL" "$KUBENS_SHA256" kubens
    install_tool kubelogin "$KUBELOGIN_VERSION" "$KUBELOGIN_URL" "$KUBELOGIN_SHA256" kubelogin
    ln -sfn "$OPT/kubelogin-$KUBELOGIN_VERSION/kubelogin" "$BIN/kubectl-oidc_login"
    install_tool talosctl "$TALOSCTL_VERSION" "$TALOSCTL_URL" "$TALOSCTL_SHA256" talosctl
    install_tool lean-ctx "$LEANCTX_VERSION" "$LEANCTX_URL" "$LEANCTX_SHA256" lean-ctx
    install_awscli
    install_claude
    install_mcp_gopls
    install_pre_commit
}

# Claude Code installs itself (~/.local/share/claude, ~/.local/bin/claude) from the pinned binary.
# Skipped once any version is present: it updates itself, and a re-run must not downgrade it.
install_claude() {
    [[ -x $BIN/claude ]] && return
    log "claude $CLAUDE_VERSION"
    local tmp
    tmp=$(mktemp -d)
    fetch_verified "$CLAUDE_URL" "$CLAUDE_SHA256" "$tmp/claude"
    chmod +x "$tmp/claude"
    "$tmp/claude" install "$CLAUDE_VERSION" >/dev/null
    rm -rf "$tmp"
}

install_mcp_gopls() {
    "$BIN/go" version -m "$HOME/go/bin/mcp-gopls" 2>/dev/null |
        grep -qE "mod\s+github.com/hloiseau/mcp-gopls/v2\s+$MCP_GOPLS_VERSION\s" && return
    log "mcp-gopls $MCP_GOPLS_VERSION"
    "$BIN/go" install "github.com/hloiseau/mcp-gopls/v2/cmd/mcp-gopls@$MCP_GOPLS_VERSION"
}

# pre-commit as a uv tool in ~/.local/bin; clone-projects runs `pre-commit install` in each repo
# that has a .pre-commit-config.yaml.
install_pre_commit() {
    "$BIN/pre-commit" --version 2>/dev/null | grep -qx "pre-commit $PRE_COMMIT_VERSION" && return
    log "pre-commit $PRE_COMMIT_VERSION"
    "$BIN/uv" tool install --force "pre-commit==$PRE_COMMIT_VERSION" >/dev/null
}

# Claude Code setup that lives outside the tracked files: skill links, the user-scope MCP servers
# in ~/.claude.json, and the plugins settings.json enables (each added once). claude.ai connectors
# (Gmail, Drive, Calendar, Docs) come with the account login. CLAUDE.md, settings.json, rules and
# ~/.config/lean-ctx/config.toml are tracked; lean-ctx's plugin marketplace is its claude-mod dir.
setup_claude() {
    mkdir -p "$HOME/.claude/skills"
    local skill
    for skill in "$HOME/projects/.skills"/*/; do
        ln -sfn "${skill%/}" "$HOME/.claude/skills/$(basename "$skill")"
    done
    local claude="$BIN/claude"
    "$claude" mcp get lean-ctx >/dev/null 2>&1 ||
        "$claude" mcp add -s user lean-ctx -- "$BIN/lean-ctx"
    "$claude" mcp get mcp-gopls >/dev/null 2>&1 ||
        "$claude" mcp add -s user mcp-gopls -- "$HOME/go/bin/mcp-gopls"
    "$claude" mcp get opentofu >/dev/null 2>&1 ||
        "$claude" mcp add -s user --transport http opentofu https://mcp.opentofu.org/mcp
    "$BIN/lean-ctx" claude-mod status 2>/dev/null | grep -q ': installed' ||
        "$BIN/lean-ctx" claude-mod install
    local installed plugin marketplaces
    marketplaces=$("$claude" plugin marketplace list 2>/dev/null)
    grep -qF pane-notify <<<"$marketplaces" || "$claude" plugin marketplace add T-MSD/pane-notify
    installed=$("$claude" plugin list 2>/dev/null)
    for plugin in lean-ctx@lean-ctx pyright-lsp@claude-plugins-official pane-notify@pane-notify; do
        grep -qF "$plugin" <<<"$installed" || "$claude" plugin install "$plugin"
    done
}

# Clones url ($1) into dir ($3) if missing and checks out ref ($2).
git_pinned() {
    local url=$1 ref=$2 dir=$3
    [[ -d $dir/.git ]] || git clone -q "$url" "$dir"
    if [[ $(git -C "$dir" rev-parse HEAD) != $(git -C "$dir" rev-parse -q --verify "$ref^{commit}" || true) ]]; then
        git -C "$dir" fetch -q --tags origin
        git -C "$dir" -c advice.detachedHead=false checkout -q "$ref"
    fi
}

install_node() {
    if [[ -d $HOME/.nvm && ! -d $HOME/.nvm/.git ]]; then
        log "$HOME/.nvm exists without git; leaving it as is"
    else
        git_pinned https://github.com/nvm-sh/nvm.git "$NVM_REF" "$HOME/.nvm"
    fi
    set +u
    # shellcheck source=/dev/null
    source "$HOME/.nvm/nvm.sh"
    nvm ls "$NODE_VERSION" >/dev/null 2>&1 || { log "node $NODE_VERSION"; nvm install "$NODE_VERSION" >/dev/null; }
    nvm alias default "$NODE_VERSION" >/dev/null
    set -u
}

# tpm lives in ~/.tmux/plugins (tmux.conf runs it from there); plugins install under
# ~/.config/tmux/plugins. install_plugins needs a running server to read tmux.conf.
install_tmux_plugins() {
    git_pinned https://github.com/tmux-plugins/tpm.git "$TPM_REF" "$HOME/.tmux/plugins/tpm"
    tmux new-session -d -s bootstrap-tpm 2>/dev/null || true
    "$HOME/.tmux/plugins/tpm/bin/install_plugins" >/dev/null
    tmux kill-session -t bootstrap-tpm 2>/dev/null || true
}

# A headless start installs the plugins (vim.pack, at the nvim-pack-lock.json revisions), then
# waits for the nvim config to install tree-sitter-cli and the base treesitter parsers. A second
# one installs the Mason tools listed in lsp.lua when any of them is missing (keep both lists equal).
install_nvim_plugins() {
    log "nvim plugins (vim.pack) + treesitter parsers"
    timeout 600 "$BIN/nvim" --headless \
        -c 'lua vim.wait(300000, function() return vim.g.mihailo_ts_ready end, 500)' \
        -c 'qa' >/dev/null 2>&1 ||
        log "nvim setup reported errors; open nvim and check :messages"
    local mason="$HOME/.local/share/nvim/mason/bin"
    local tool absent=0
    for tool in shellcheck shfmt tflint yamllint; do [[ -x $mason/$tool ]] || absent=1; done
    ((absent)) || return 0
    log "nvim Mason tools"
    timeout 600 "$BIN/nvim" --headless \
        -c 'exe "MasonInstall " . join(g:mihailo_mason_tools)' \
        -c 'qa' >/dev/null 2>&1 ||
        log "Mason tool install failed; run :MasonInstall shellcheck shfmt tflint yamllint in nvim"
}

# Creates ~/.zshrc.local (untracked machine-local values) from the template once.
install_local_env() {
    [[ -f $HOME/.zshrc.local ]] && return
    log "$HOME/.zshrc.local from template: fill in the values"
    cp "$HOME/setup/zshrc.local.example" "$HOME/.zshrc.local"
}

set_login_shell() {
    [[ $(getent passwd "$USER" | cut -d: -f7) == */zsh ]] && return
    log "login shell -> zsh"
    chsh -s "$(command -v zsh)"
}

# Logs gh in (it can create and upload an SSH key), then moves the dotfiles remote to SSH.
github_auth() {
    if ! gh auth status >/dev/null 2>&1; then
        [[ -t 0 ]] || { log "skip gh auth (no terminal)"; return; }
        gh auth login --git-protocol ssh --web
    fi
    git -C "$HOME" remote set-url origin git@github.com:MihailoPlavsic34/dotfiles.git
}

# Clones the projects, then makes AWS and SOPS usable: ~/.aws/config from platform/infra, an SSO
# session (browser login only when needed), each project's age key from SSM, and kubectl's Google
# login to the homelab (first time only; needs Tailscale with accepted routes). Each step skips
# itself when its prerequisite (gh login, platform/infra, filled-in ~/.zshrc.local) is missing.
run_project_scripts() {
    local bin="$HOME/projects/bin"
    if gh auth status >/dev/null 2>&1; then "$bin/clone-projects"; else log "skip clone (gh not logged in)"; fi
    local backup="$HOME/projects/platform/infra/bin/backup"
    [[ -x $backup ]] && ln -sfn "$backup" "$BIN/backup"
    "$bin/aws-config-sync"
    if [[ -t 0 ]] && "$HOME/bin/aws-sso-login" org-admin; then
        "$bin/sops-key-sync"
        [[ -f $HOME/.kube/homelab ]] || "$bin/kubectl-login" ||
            log "skip kubectl login (connect Tailscale, then run: kubectl-login)"
    else
        log "skip AWS login, SOPS keys, kubectl login (fill in ~/.zshrc.local, then run: awslogin && sops-key-sync && kubectl-login)"
    fi
}

main() {
    install_apt
    install_tools
    install_node
    install_tmux_plugins
    install_nvim_plugins
    setup_claude
    install_local_env
    set_login_shell
    github_auth
    run_project_scripts
    log "done. Open a new terminal so zsh, PATH and direnv take effect."
}

main "$@"
