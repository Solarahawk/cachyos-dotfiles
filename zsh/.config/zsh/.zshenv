# ~/.config/zsh/.zshenv

# ---------- XDG base directories ----------
# Centralizes config/cache/data locations
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_CACHE_HOME="$HOME/.cache"
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_STATE_HOME="$HOME/.local/state"

# ---------- Editor ----------
# Default editor used by git, crontab, etc.
export EDITOR="nvim"
export VISUAL="nvim"

# ---------- Pager ----------
if command -v bat >/dev/null 2>&1; then
  export MANPAGER="bat -l man -p"
fi

# ---------- lazygit theme ----------
# Layer a theme over lazygit's own config.yml: Monokai Charcoal Ember in dark mode, Blueberry Peach in light mode.
# Variant follows macOS appearance (same as bat's --theme="auto:system").
if [[ "$(defaults read -g AppleInterfaceStyle 2>/dev/null)" == Dark ]]; then
  _lg_theme="$XDG_CONFIG_HOME/themes/monokai-charcoal-ember/lazygit/monokai_charcoal_ember.yml"
else
  _lg_theme="$XDG_CONFIG_HOME/themes/blueberry-peach/ports/lazygit/blueberry_peach_light.yml"
fi
export LG_CONFIG_FILE="$XDG_CONFIG_HOME/lazygit/config.yml,$_lg_theme"
unset _lg_theme

# ---------- GPG ----------
#export GPG_TTY=$(tty)

# ---------- PATH ----------
# Personal binaries/scripts
export PATH="$HOME/.local/bin:$PATH"
export PATH="$HOME/.volta/bin:$PATH"
export PATH="$PATH:/Users/ndrollin/sqlpackage/sqlpackage"
#export PATH="$PATH:$(brew --prefix rustup)/bin"

