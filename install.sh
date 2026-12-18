#!/usr/bin/env bash
# Reapply these dotfiles on a CachyOS install.
#   ./install.sh              install packages, set zsh as login shell, back up conflicting files, stow all packages
#   ./install.sh --link-only  only back up conflicting files and stow (no packages, no chsh)
#   ./install.sh --dry-run    show what would be backed up and linked, change nothing
# DOTFILES_TARGET overrides the target directory (default: $HOME), e.g. for testing.
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET="${DOTFILES_TARGET:-$HOME}"
STOW_PACKAGES=(zsh hypr noctalia steam ssh themes atuin ghostty lazygit starship)
MODE="${1:-full}"

# Folders that must stay real directories, never links into the repo:
#   .ssh                       private (700) and holds known_hosts
#   .local/share/applications  apps (Steam games, etc.) write their own launchers here
KEEP_REAL=(.ssh .local .local/share .local/share/applications .config)

# Move files that would block stow (real files where a package wants a link) into
# a timestamped backup folder, keeping their paths. Then remove directories left
# empty, so stow can link whole folders (apps that rewrite their config by
# replacing the file, like Noctalia's settings, then still write into the repo).
backup_conflicts() {
  local dry="${1:-}" backup pkg rel src tgt moved=0
  backup="$TARGET/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
  for pkg in "${STOW_PACKAGES[@]}"; do
    while IFS= read -r -d '' rel; do
      rel="${rel#./}"
      src="$DOTFILES/$pkg/$rel"
      tgt="$TARGET/$rel"
      [[ -e "$tgt" || -L "$tgt" ]] || continue
      # Already linked into this repo (directly or through a linked parent folder)
      [[ "$(readlink -f "$tgt")" == "$(readlink -f "$src")" ]] && continue
      if [[ -n "$dry" ]]; then
        echo "    would back up: ~/${rel}"
      else
        mkdir -p "$backup/$(dirname "$rel")"
        mv "$tgt" "$backup/$rel"
        echo "    backed up: ~/${rel}"
      fi
      moved=1
    done < <(cd "$DOTFILES/$pkg" && find . \( -type f -o -type l \) -print0)

    # Remove folders the backup left empty, deepest first. Only folders that also
    # exist in this package are touched, and never the ones in KEEP_REAL.
    [[ -z "$dry" ]] || continue
    while IFS= read -r rel; do
      rel="${rel#./}"
      [[ " ${KEEP_REAL[*]} " == *" $rel "* ]] && continue
      [[ -d "$TARGET/$rel" && ! -L "$TARGET/$rel" ]] || continue
      rmdir "$TARGET/$rel" 2>/dev/null || true
    done < <(cd "$DOTFILES/$pkg" && find . -mindepth 1 -type d | awk '{ print gsub("/", "/"), $0 }' | sort -rn | cut -d' ' -f2-)
  done
  if (( moved )) && [[ -z "$dry" ]]; then
    echo "    originals saved in $backup"
  fi
  return 0
}

link_dotfiles() {
  echo "==> Backing up files that would block stow"
  backup_conflicts
  # Create the KEEP_REAL folders so stow links the files inside them, not the folders
  local dir
  for dir in "${KEEP_REAL[@]}"; do mkdir -p "$TARGET/$dir"; done
  chmod 700 "$TARGET/.ssh"
  echo "==> Linking dotfiles"
  stow --dir "$DOTFILES" --target "$TARGET" --verbose=1 "${STOW_PACKAGES[@]}"
}

case "$MODE" in
  --dry-run)
    echo "==> Files that would be backed up"
    backup_conflicts dry
    echo "==> Links stow would create now (files listed above are linked after their backup)"
    { stow --dir "$DOTFILES" --target "$TARGET" --no --verbose=1 "${STOW_PACKAGES[@]}" 2>&1 || true; } \
      | grep -E '^(LINK|UNLINK|MKDIR)' | sed 's/^/    /' || echo "    (nothing new to link)"
    exit 0
    ;;
  --link-only)
    link_dotfiles
    exit 0
    ;;
  full) ;;
  *)
    echo "usage: $0 [--dry-run|--link-only]" >&2
    exit 2
    ;;
esac

echo "==> Installing packages"
mapfile -t pkgs < <(sed -e 's/#.*//' -e '/^[[:space:]]*$/d' "$DOTFILES/packages.txt")
sudo pacman -S --needed "${pkgs[@]}"

echo "==> Setting zsh as login shell"
if [[ "$(getent passwd "$USER" | cut -d: -f7)" != */zsh ]]; then
  chsh -s /usr/bin/zsh "$USER"
fi

echo "==> Creating XDG state/cache dirs used by zsh"
mkdir -p "${XDG_STATE_HOME:-$HOME/.local/state}/zsh" "${XDG_CACHE_HOME:-$HOME/.cache}/zsh"

link_dotfiles

echo "==> Installing Homebrew packages"
BREW=/home/linuxbrew/.linuxbrew/bin/brew
if [[ -x "$BREW" ]]; then
  "$BREW" bundle --file "$DOTFILES/Brewfile"
else
  echo "    Homebrew not installed; skipping Brewfile (see README: Package sources)"
fi

echo "==> Done. Log out and back in for the shell change to apply."
