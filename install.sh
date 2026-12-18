#!/usr/bin/env bash
# Reapply these dotfiles on a CachyOS install.
#   ./install.sh            install packages, set zsh as login shell, stow all packages
#   ./install.sh --dry-run  show what stow would link, change nothing
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STOW_PACKAGES=(zsh hypr noctalia steam ssh themes atuin ghostty lazygit starship)

if [[ "${1:-}" == "--dry-run" ]]; then
  stow --dir "$DOTFILES" --target "$HOME" --no --verbose=1 "${STOW_PACKAGES[@]}"
  exit 0
fi

echo "==> Installing packages"
mapfile -t pkgs < <(sed -e 's/#.*//' -e '/^[[:space:]]*$/d' "$DOTFILES/packages.txt")
sudo pacman -S --needed "${pkgs[@]}"

echo "==> Setting zsh as login shell"
if [[ "$(getent passwd "$USER" | cut -d: -f7)" != */zsh ]]; then
  chsh -s /usr/bin/zsh "$USER"
fi

echo "==> Creating XDG state/cache dirs used by zsh"
mkdir -p "${XDG_STATE_HOME:-$HOME/.local/state}/zsh" "${XDG_CACHE_HOME:-$HOME/.cache}/zsh"

echo "==> Linking dotfiles"
# Fails without changing anything if a real file is in the way;
# move it aside or bring it in with: stow --adopt <package>
stow --dir "$DOTFILES" --target "$HOME" --verbose=1 "${STOW_PACKAGES[@]}"

echo "==> Installing Homebrew packages"
BREW=/home/linuxbrew/.linuxbrew/bin/brew
if [[ -x "$BREW" ]]; then
  "$BREW" bundle --file "$DOTFILES/Brewfile"
else
  echo "    Homebrew not installed; skipping Brewfile (see README: Package sources)"
fi

echo "==> Done. Log out and back in for the shell change to apply."
