# ~/.zshenv — the only zsh file kept in $HOME.
# zsh reads this before it knows about ZDOTDIR, so point it at ~/.config/zsh
# and load the real .zshenv from there. zsh then reads .zshrc (and .zprofile/.zlogin, if present) from ZDOTDIR.
export ZDOTDIR="${XDG_CONFIG_HOME:-$HOME/.config}/zsh"
[[ -r "$ZDOTDIR/.zshenv" ]] && source "$ZDOTDIR/.zshenv"
