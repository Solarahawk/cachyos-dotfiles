# =========================================================
# Aliases
# =========================================================
alias flushdns='resolvectl flush-caches'  # systemd-resolved

# Better ls
alias ls='eza --icons'

# Detailed listing
alias ll='eza -lh --icons'

# Detailed listing including hidden files
alias la='eza -lah --icons'

# Tree view
alias tree='eza --tree --icons'

# Reuse ls completions for eza (avoids defining a separate completion function)
#compdef eza=ls

# Better cat
alias cat='bat'

# Map cd to zoxide because muscle memory is a bitch!
alias cd='z'

# Shortcut for yazi file manager
alias yy='yazi'

# =========================================================
# Core utilities
# =========================================================

alias grep='rg --color=auto'
alias diff='diff --color=auto'
alias df='df -h'

# =========================================================
# Navigation
# =========================================================

alias -- -='cd -'  # -- prevents - being parsed as a flag; cd - jumps to previous directory

# =========================================================
# Electron apps: keep secrets in GNOME Keyring
# =========================================================
# Electron doesn't recognize XDG_CURRENT_DESKTOP=mango and falls back to
# plaintext storage. Launchers get the flag from the .desktop overrides in
# ~/.local/share/applications; these cover starting them from a terminal.
# (Obsidian reads it from ~/.config/obsidian/user-flags.conf instead.)
alias claude-desktop='claude-desktop --password-store=gnome-libsecret'
alias mailspring='mailspring --password-store=gnome-libsecret'

lf() { # zsh follow lf navigation
    tmp=$(mktemp)
    command lf -last-dir-path="$tmp" "$@"
    if [ -f "$tmp" ]; then
        dir=$(cat "$tmp")
        rm -f "$tmp"
        [ -d "$dir" ] && [ "$dir" != "$(pwd)" ] && cd "$dir"
    fi
}

# =========================================================
# Editor
# =========================================================

alias vim='nvim'

# =========================================================
# Git
# =========================================================

alias gi='git init'
alias ga='git add .'
alias gci='git commit -m "initial commit"'
alias gmb='git branch -M main'
alias gpm='git push -u origin main'
alias glog='PAGER="less -F -X" git log'                              # -F quit if one screen, -X no clear on exit
alias gadog='PAGER="less -F -X" git log --all --decorate --oneline --graph'

alias lg='lazygit'

