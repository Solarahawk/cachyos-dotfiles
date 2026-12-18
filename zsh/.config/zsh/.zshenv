# ~/.config/zsh/.zshenv

# ---------- XDG base directories ----------
# Centralizes config/cache/data locations
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_CACHE_HOME="$HOME/.cache"
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_STATE_HOME="$HOME/.local/state"

# zsh writes history to $XDG_STATE_HOME/zsh and its completion cache to $XDG_CACHE_HOME/zsh
[[ -d "$XDG_STATE_HOME/zsh" && -d "$XDG_CACHE_HOME/zsh" ]] || mkdir -p "$XDG_STATE_HOME/zsh" "$XDG_CACHE_HOME/zsh"

# ---------- Editor ----------
# Default editor used by git, crontab, etc.
export EDITOR="nvim"
export VISUAL="nvim"

# ---------- Pager ----------
if command -v bat >/dev/null 2>&1; then
  export MANPAGER="bat -l man -p"
fi

# ---------- SSH ----------
# Bitwarden desktop's SSH agent. Hyprland sets this too; this covers console logins.
export SSH_AUTH_SOCK="$HOME/.bitwarden-ssh-agent.sock"

# ---------- GPG ----------
#export GPG_TTY=$(tty)

# ---------- PATH ----------
# Volta (Node.js toolchain manager, installed with Homebrew)
export VOLTA_HOME="$HOME/.volta"

# Personal binaries/scripts, then Volta's shims
export PATH="$HOME/.local/bin:$PATH"
export PATH="$VOLTA_HOME/bin:$PATH"
