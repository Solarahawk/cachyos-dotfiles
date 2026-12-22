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

# ---------- Starship ----------
# Keep starship's config in its own XDG folder (with its reference themes) instead of ~/.config/starship.toml
[[ -r "$XDG_CONFIG_HOME/starship/starship.toml" ]] && export STARSHIP_CONFIG="$XDG_CONFIG_HOME/starship/starship.toml"

# ---------- lazygit theme ----------
# Layer Monokai Charcoal Ember over lazygit's own config.yml (needs config/lazygit and config/themes linked)
_lg_theme="$XDG_CONFIG_HOME/themes/monokai-charcoal-ember/lazygit/monokai_charcoal_ember.yml"
if [[ -r "$XDG_CONFIG_HOME/lazygit/config.yml" && -r "$_lg_theme" ]]; then
  export LG_CONFIG_FILE="$XDG_CONFIG_HOME/lazygit/config.yml,$_lg_theme"
fi
unset _lg_theme

# ---------- SSH ----------
# Bitwarden desktop's SSH agent. Also reaches GUI apps: the display manager starts the
# session through a zsh login shell, so Plasma and the systemd user manager inherit it.
export SSH_AUTH_SOCK="$HOME/.bitwarden-ssh-agent.sock"

# ---------- GPG ----------
#export GPG_TTY=$(tty)

# ---------- PATH ----------
# Volta (Node.js toolchain manager, installed with Homebrew)
export VOLTA_HOME="$HOME/.volta"

# Personal binaries/scripts, then Volta's shims
export PATH="$HOME/.local/bin:$PATH"
export PATH="$VOLTA_HOME/bin:$PATH"
