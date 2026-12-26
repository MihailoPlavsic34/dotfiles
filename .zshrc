eval "$(starship init zsh)"
command -v direnv >/dev/null && eval "$(direnv hook zsh)"

#aliases
alias ll='ls -la'
alias vim='nvim'
alias k='kubectl'
alias tg='terragrunt'
alias tgf='terragrunt'
alias tf='tofu'
alias kc='kubectx'
alias kx='kubens'

# setup PATH
export PATH=$PATH:/usr/local/go/bin
export PATH=$PATH:/usr/local/bin
export PATH=$PATH:/usr/local/bin/zig-linux-x86_64-0.14.0
export PATH=$PATH:/opt/nvim-linux64/bin
export PATH="$PATH:$HOME/.local/share/nvim/mason/bin"
# when a different GO version is needed
# export PATH=$PATH:/path/to/different/go/version

# JVM + Android toolchain (Linux-native; the Windows Android Studio SDK under
# /mnt/c is unusable from WSL because its build tools are .exe/.bat/.dll)
# Temurin, not the apt openjdk-17 package: that one installs a JRE only (no javac), which
# Gradle's Java toolchain and the Android Gradle Plugin both reject.
export JAVA_HOME="$HOME/.local/opt/jdk-17.0.21+9"
export PATH="$JAVA_HOME/bin:$PATH"
export ANDROID_HOME="$HOME/Android/Sdk"
export ANDROID_SDK_ROOT="$ANDROID_HOME" # deprecated, but some Gradle plugins still read it
export PATH="$PATH:$HOME/.local/opt/gradle-9.8.2/bin"
export PATH="$PATH:$ANDROID_HOME/cmdline-tools/latest/bin"
export PATH="$PATH:$ANDROID_HOME/platform-tools"
export PATH="$PATH:$ANDROID_HOME/emulator"

export XDG_DATA_DIRS=$XDG_DATA_DIRS:/var/lib/flatpak/exports/share
export XDG_DATA_DIRS=$XDG_DATA_DIRS:$HOME/.local/share/flatpak/exports/share

# setup KUBECONFIG: all clusters at once, switch with kc. homelab is the Google login (kubectl-login).
export KUBECONFIG="$HOME/.kube/config:$HOME/.kube/homelab"

# setup HISTORY
HISTFILE="$HOME/.zsh_history"
HISTSIZE=10000000
SAVEHIST=10000000
setopt EXTENDED_HISTORY
setopt INC_APPEND_HISTORY        # Write to the history file immediately, not when the shell exits.
setopt SHARE_HISTORY             # Share history between all sessions.
setopt HIST_IGNORE_DUPS          # Don't record an entry that was just recorded again.

# load nvm
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

# setup tenv
export TENV_AUTO_INSTALL=true

# zsh_hacks
bindkey "5C" forward-word
bindkey "5D" backward-word
bindkey "3C" forward-word
bindkey "3D" backward-word

# Generated for envman. Do not edit.
[ -s "$HOME/.config/envman/load.sh" ] && source "$HOME/.config/envman/load.sh"
export PATH=$PATH:$HOME/go/bin
export PATH="$HOME/.local/bin:$PATH"

# setup fzf (ctrl+r); after PATH, so the key bindings and the fzf they run are the same version
if command -v fzf >/dev/null; then source <(fzf --zsh); elif [ -f ~/.fzf.zsh ]; then source ~/.fzf.zsh; fi

# lean-ctx shell hook — begin
if [ -f "$HOME/.config/lean-ctx/shell-hook.zsh" ]; then
. "$HOME/.config/lean-ctx/shell-hook.zsh"
fi
# lean-ctx shell hook — end

# >>> lean-ctx agent aliases >>>
alias claude='LEAN_CTX_AGENT=1 BASH_ENV="$HOME/.bashenv" claude'
alias codebuddy='LEAN_CTX_AGENT=1 BASH_ENV="$HOME/.bashenv" codebuddy'
alias codex='LEAN_CTX_AGENT=1 BASH_ENV="$HOME/.bashenv" codex'
alias gemini='LEAN_CTX_AGENT=1 BASH_ENV="$HOME/.bashenv" gemini'
# <<< lean-ctx agent aliases <<<

# pnpm
export PNPM_HOME="$HOME/.local/share/pnpm"
case ":$PATH:" in
  ":$PNPM_HOME/bin:"*) ;;
  *) export PATH="$PNPM_HOME/bin:$PATH" ;;
esac
# pnpm end
export PATH="$HOME/bin:$HOME/projects/bin:$PATH"
# tpm installs plugins next to the XDG tmux.conf, not under ~/.tmux
[ -f "$HOME/.config/tmux/plugins/pane-notify/pane-notify.zsh" ] && source "$HOME/.config/tmux/plugins/pane-notify/pane-notify.zsh"

# `awslogin [profile]`: pick a profile (fzf over ~/.aws/config when none is given), log in to IAM
# Identity Center only when the session is invalid, then export AWS_PROFILE in this shell.
# The work is in ~/bin/aws-sso-login and ~/bin/aws-profiles; values come from ~/.zshrc.local.
awslogin() {
    local profile=$1 profiles
    if [[ -z $profile ]]; then
        profiles=$(aws-profiles)
        if [[ -z $profiles ]]; then
            profile=org-admin
        else
            profile=$(print -r -- "$profiles" | fzf --prompt='aws profile> ' --height=40% --reverse \
                --header="current: ${AWS_PROFILE:-none}" \
                --preview='aws-profiles --show {}' --preview-window=right,50%) || return
        fi
    fi
    aws-sso-login "$profile" && export AWS_PROFILE=$profile
}

# `awslogout`: end the SSO session everywhere and drop AWS_PROFILE. IO: clears ~/.aws/sso/cache.
awslogout() {
    aws sso logout
    unset AWS_PROFILE
}

# Machine-local values and secrets: never tracked (see ~/setup/zshrc.local.example).
[ -f "$HOME/.zshrc.local" ] && source "$HOME/.zshrc.local"
