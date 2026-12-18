
# =========================================================
# History
# =========================================================

HISTFILE="$XDG_STATE_HOME/zsh/history"
HISTSIZE=100000
SAVEHIST=100000

setopt APPEND_HISTORY
setopt SHARE_HISTORY
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_EXPIRE_DUPS_FIRST
setopt HIST_FIND_NO_DUPS

# =========================================================
# Shell behaviour
# =========================================================

setopt AUTOCD
setopt NOBEEP
setopt NUMERIC_GLOB_SORT  # sort file10 after file9, not after file1

# =========================================================
# Smart directory navigation & lf
# =========================================================

# Initialize zoxide
eval "$(zoxide init zsh)"

# =========================================================
# Homebrew
# =========================================================
# Here rather than .zprofile: Linux terminals and Hyprland don't start login
# shells, so .zprofile wouldn't run. Keep Homebrew's env vars, but move its
# dirs to the END of PATH so pacman's tools always win.
typeset -U path fpath  # no duplicates when shells are nested
if [[ -x /home/linuxbrew/.linuxbrew/bin/brew ]]; then
  eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv zsh)"
  path=(${path:#/home/linuxbrew/.linuxbrew/*} /home/linuxbrew/.linuxbrew/bin /home/linuxbrew/.linuxbrew/sbin)
fi

# =========================================================
# Completion
# =========================================================

# Load completion system once, after every fpath change
# (including Homebrew's site-functions, added just above)
autoload -Uz compinit

# Initialize completion with cached metadata file
compinit -d "$XDG_CACHE_HOME/zsh/zcompdump"

# Enable interactive completion menu selection
zstyle ':completion:*' menu select

# Make completion case-insensitive
# Example: "doc" can complete to "Documents"
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'  # lowercase input matches upper and lower

# =========================================================
# Plugins
# =========================================================
# Loaded before fzf and atuin: zsh-vi-mode resets key bindings when it
# initializes, so anything that binds keys must come after it.
source "$ZDOTDIR/plugins.zsh"

# =========================================================
# Fuzzy finder
# =========================================================
# Ctrl-T (files), Ctrl-R (history, overridden by atuin below), Alt-C (cd)
source <(fzf --zsh)

# Worktrunk
if command -v wt >/dev/null 2>&1; then eval "$(command wt config shell init zsh)"; fi

# Shell history search (binds Ctrl-R and Up)
eval "$(atuin init zsh)"

# =========================================================
# Modular Config Files
# =========================================================

# fzf configuration
source "$ZDOTDIR/fzf.zsh"

# Bitwarden helpers for API tokens (bwu, bwget, load-tokens)
source "$ZDOTDIR/bitwarden.zsh"

# Aliases
source "$ZDOTDIR/aliases.zsh"

# Custom keybindings
source "$ZDOTDIR/bindings.zsh"

# Prompt/theme
source "$ZDOTDIR/prompt.zsh"
