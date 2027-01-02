#!/usr/bin/env bash
# Reapply these dotfiles on a CachyOS install.
#   ./install.sh              install packages, set zsh as login shell, join the gamemode group, mask the Steam session's autologin, back up conflicting files, link everything
#   ./install.sh --link-only  only back up conflicting files and link (no packages, chsh or groups)
#   ./install.sh --dry-run    show what would be backed up and linked, change nothing
# DOTFILES_TARGET overrides the home directory to link into (default: $HOME), e.g. for testing.
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET="${DOTFILES_TARGET:-$HOME}"
MODE="${1:-full}"

# Two stow roots, as "folder-in-repo:target-under-home":
#   config/  each app folder is that app's ~/.config/<app> folder
#   home/    the few files that live outside ~/.config, laid out like ~
ROOTS=("config:.config" "home:")

# Folders (relative to home) that must stay real directories, never links into the repo:
#   .config                    holds many other apps' folders
#   .ssh                       private (700) and holds known_hosts
#   .local/share/applications  apps (Steam games, etc.) write their own launchers here
#   .local/bin                 other tools (pipx, uv, etc.) install their commands here
#   .config/obsidian           Obsidian keeps its app data here; only user-flags.conf is tracked
#   .config/systemd/user       systemctl --user enable/mask writes its links here
#   .local/share/dbus-1/services  only the Secret Service override is tracked; apps may add others
KEEP_REAL=(.config .ssh .local .local/bin .local/share .local/share/applications .local/share/dbus-1 .local/share/dbus-1/services .config/obsidian .config/systemd .config/systemd/user)

# Path under home for a path inside a root ("" means home itself)
target_rel() { local sub="$1" rel="$2"; echo "${sub:+$sub/}$rel"; }

# Move files that would block stow (real files where the repo wants a link) into
# a timestamped backup folder, keeping their paths. Then remove directories left
# empty, so stow can link whole folders (apps that rewrite their config by
# replacing the file, then still write into the repo).
backup_conflicts() {
  local dry="${1:-}" backup root pkg sub rel trel src tgt moved=0
  backup="$TARGET/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
  for root in "${ROOTS[@]}"; do
    pkg="${root%%:*}" sub="${root#*:}"
    while IFS= read -r -d '' rel; do
      rel="${rel#./}"
      trel="$(target_rel "$sub" "$rel")"
      src="$DOTFILES/$pkg/$rel"
      tgt="$TARGET/$trel"
      [[ -e "$tgt" || -L "$tgt" ]] || continue
      # Already linked into this repo (directly or through a linked parent folder)
      [[ "$(readlink -f "$tgt")" == "$(readlink -f "$src")" ]] && continue
      if [[ -n "$dry" ]]; then
        echo "    would back up: ~/${trel}"
      else
        mkdir -p "$backup/$(dirname "$trel")"
        mv "$tgt" "$backup/$trel"
        echo "    backed up: ~/${trel}"
      fi
      moved=1
    done < <(cd "$DOTFILES/$pkg" && find . \( -type f -o -type l \) -print0)

    # Remove folders the backup left empty, deepest first. Only folders that also
    # exist in the repo are touched, and never the ones in KEEP_REAL.
    [[ -z "$dry" ]] || continue
    while IFS= read -r rel; do
      trel="$(target_rel "$sub" "${rel#./}")"
      [[ " ${KEEP_REAL[*]} " == *" $trel "* ]] && continue
      [[ -d "$TARGET/$trel" && ! -L "$TARGET/$trel" ]] || continue
      rmdir "$TARGET/$trel" 2>/dev/null || true
    done < <(cd "$DOTFILES/$pkg" && find . -mindepth 1 -type d | awk '{ print gsub("/", "/"), $0 }' | sort -rn | cut -d' ' -f2-)
  done
  if (( moved )) && [[ -z "$dry" ]]; then
    echo "    originals saved in $backup"
  fi
  return 0
}

# Add GitHub's ed25519 host key to known_hosts, but only if its fingerprint matches
# the one GitHub publishes (docs.github.com: "GitHub's SSH key fingerprints").
GITHUB_ED25519_FP="SHA256:+DiY3wvvV6TuJJhbpZisF/zLDA0zPMSvHdkr4UvCOqU"
add_github_host_key() {
  local kh="$TARGET/.ssh/known_hosts" key fp
  if [[ -f "$kh" ]] && ssh-keygen -F github.com -f "$kh" >/dev/null 2>&1; then
    echo "    already in known_hosts"
    return 0
  fi
  key="$(ssh-keyscan -t ed25519 github.com 2>/dev/null)"
  fp="$(ssh-keygen -lf - <<<"$key" 2>/dev/null | awk '{print $2}')"
  if [[ -n "$key" && "$fp" == "$GITHUB_ED25519_FP" ]]; then
    echo "$key" >>"$kh" && chmod 600 "$kh"
    echo "    added (fingerprint $fp verified)"
  else
    echo "    WARNING: GitHub's host key fingerprint didn't match (got: ${fp:-none}); not added" >&2
  fi
}

# Run stow for every root; extra arguments (e.g. --no) are passed through
stow_roots() {
  local root
  for root in "${ROOTS[@]}"; do
    stow --dir "$DOTFILES" --target "$TARGET/${root#*:}" --verbose=1 "$@" "${root%%:*}"
  done
}

link_dotfiles() {
  echo "==> Backing up files that would block stow"
  backup_conflicts
  # Create the KEEP_REAL folders so stow links the entries inside them, not the folders
  local dir
  for dir in "${KEEP_REAL[@]}"; do mkdir -p "$TARGET/$dir"; done
  chmod 700 "$TARGET/.ssh"
  echo "==> Linking dotfiles"
  stow_roots
}

case "$MODE" in
  --dry-run)
    echo "==> Files that would be backed up"
    backup_conflicts dry
    echo "==> Links stow would create now (files listed above are linked after their backup)"
    { stow_roots --no 2>&1 || true; } \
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

echo "==> Adding $USER to the gamemode group"
# gamemode's limits and polkit rule only let this group raise a game's priority
# and change system settings without a password prompt. Takes effect at the next login.
if ! id -nG "$USER" | grep -qw gamemode; then
  sudo usermod -aG gamemode "$USER"
fi

echo "==> Keeping the login screen's session choice"
# gamescope-session-cachyos enables a service in every graphical session that
# points the login manager's autologin at the Steam session (SteamOS behaviour).
# Sessions here are picked at the login screen, so mask it.
systemctl --user mask cachyos-gamescope-autologin.service

echo "==> Creating XDG state/cache dirs used by zsh"
mkdir -p "${XDG_STATE_HOME:-$HOME/.local/state}/zsh" "${XDG_CACHE_HOME:-$HOME/.cache}/zsh"

link_dotfiles

echo "==> Enabling the SSH agent and the KeePassXC sync; handing secrets to KeePassXC"
# OpenSSH's agent, at the SSH_AUTH_SOCK that .profile and .zshenv set; KeePassXC adds the
# GitHub key to it. The Google Drive sync runs when ~/KeePassXC changes and every 5 minutes;
# it's skipped until that folder, rclone's Google Drive remote and a first
# 'kdbx-sync --resync' exist (see README: KeePassXC sync).
# KeePassXC provides the Secret Service, so GNOME Keyring's socket is masked; the
# D-Bus override in home/.local/share/dbus-1/services starts KeePassXC instead.
systemctl --user daemon-reload
systemctl --user enable ssh-agent.socket kdbx-sync.path kdbx-sync.timer
systemctl --user mask gnome-keyring-daemon.socket

echo "==> Setting up the DMS login screen (greetd)"
# dms-greeter enable points greetd at the greeter, disables SDDM and enables greetd.
# The greeter then runs MangoWM with system/greetd/mango.conf, which reads DMS's display
# and input files from ~/.config/mango/dms (scale 2). system/pam.d/greetd is greetd's stock
# file (no GNOME Keyring: KeePassXC holds the secrets). Sync (after the links, which hold DMS's settings) copies the DMS look.
sed "s|@HOME@|$HOME|g" "$DOTFILES/system/greetd/mango.conf" | sudo tee /etc/greetd/mango.conf >/dev/null
sudo install -m 644 "$DOTFILES/system/pam.d/greetd" /etc/pam.d/greetd
DMS_PRIVESC=sudo dms-greeter enable --yes --compositor mango
if ! grep -q -- '-C /etc/greetd/mango.conf' /etc/greetd/config.toml; then
  sudo sed -i 's|^command = "\(/usr/bin/dms-greeter [^"]*\)"|command = "\1 -C /etc/greetd/mango.conf"|' /etc/greetd/config.toml
fi
DMS_PRIVESC=sudo dms-greeter sync --yes

echo "==> Turning off Bluetooth ERTM, for the Xbox controller"
# With ERTM on, the Xbox One S controller connects over Bluetooth but never becomes a
# gamepad (see README: Gaming). Read when the bluetooth module loads: takes effect at reboot.
sudo install -m 644 "$DOTFILES/system/modprobe.d/bluetooth.conf" /etc/modprobe.d/bluetooth.conf

echo "==> Trusting GitHub's SSH host key"
add_github_host_key

echo "==> Installing Homebrew"
BREW=/home/linuxbrew/.linuxbrew/bin/brew
if [[ -x "$BREW" ]]; then
  echo "    already installed"
else
  # Official installer into the default prefix (Homebrew Tier 1 requirement).
  # NONINTERACTIVE skips its "press Enter" prompt; it still asks for sudo to create /home/linuxbrew.
  NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  # Its "Next steps" PATH advice is not needed: config/zsh/.zshrc loads Homebrew, last in PATH.
fi

echo "==> Installing Homebrew packages"
"$BREW" bundle --file "$DOTFILES/Brewfile"

echo "==> Done. Log out and back in, then finish the manual steps in the README (First-time setup)."
