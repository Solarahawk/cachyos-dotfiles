# cachyos-dotfiles

Dotfiles for CachyOS with KDE Plasma, managed with [GNU Stow](https://www.gnu.org/software/stow/).

- **Now:** KDE Plasma 6 on Wayland, the gaming-first desktop, installed by the CachyOS installer (KDE Plasma edition, `plasma-login-manager`). Plasma's own settings are made in System Settings and aren't tracked here yet.
- **Planned (phase 2):** a Sway session for work, with its config in `config/sway/`.
- **Previous install:** the Hyprland and Noctalia configs are kept, unlinked, in `dormant/`.

## Layout

Two folders are linked with stow. Each one mirrors the folder it's linked into:

- **`config/` → `~/.config`**: each folder inside is that app's `~/.config/<app>` folder, linked as a whole.
- **`home/` → `~`**: the few files that live outside `~/.config`.

Other folders in `~/.config` are left alone; only what's in the repo is linked. To track another app, move its folder into `config/` and run `./install.sh --link-only`.

| Path in repo | Linked as | What it is |
|---|---|---|
| `config/zsh/` | `~/.config/zsh/` | zsh config, kept under XDG via `ZDOTDIR` |
| `home/.zshenv` | `~/.zshenv` | Points zsh at `~/.config/zsh` (the only zsh file in `~`) |
| `config/themes/` | `~/.config/themes/` | Custom themes for many apps, starting with Monokai Charcoal Ember; other configs link or point into it |
| `config/atuin/` | `~/.config/atuin/` | Shell history: daemon-backed fuzzy search, Enter runs the selected command |
| `config/ghostty/` | `~/.config/ghostty/` | Terminal: JetBrains Mono, Monokai Charcoal Ember (dark) / Blueberry Peach (light) |
| `config/git/` | `~/.config/git/` | Git identity, `init.defaultBranch`, and commit signing with the GitHub SSH key from Bitwarden's agent (`allowed_signers` lets `git log --show-signature` check them). A `~/.gitconfig` would override it, so don't keep one |
| `config/lazygit/` | `~/.config/lazygit/` | Git TUI; theme layered on via `LG_CONFIG_FILE` in `config/zsh/.zshenv` |
| `config/starship/` | `~/.config/starship/` | Prompt, bracketed module style; found via `STARSHIP_CONFIG` in `config/zsh/.zshenv` |
| `home/.ssh/` | `~/.ssh/config`, `~/.ssh/*.pub` | SSH host config and public keys; private keys stay in Bitwarden's SSH agent |
| `home/.local/share/applications/steam.desktop` | same path under `~` | Steam launcher with `GDK_SCALE=2` for the 2x HiDPI screen |

Also:

- `packages.txt`: pacman packages to install
- `Brewfile`: Homebrew packages to install (see Package sources)
- `install.sh`: installs packages, sets zsh as login shell, links `config/` and `home/`, runs `brew bundle`
- `docs/planning/`: notes on planned changes, not yet applied
- `dormant/`: configs for apps that aren't installed now, kept for later and **not linked**: `dormant/hypr/` (Hyprland, Lua config) and `dormant/noctalia/` (Noctalia shell) from the previous install. To use one again, `git mv dormant/<app> config/<app>` and run `./install.sh --link-only`.

## Package sources

Install from the first source that has the package:

1. **pacman** (Arch + CachyOS repos) → `packages.txt`. Never enable Chaotic-AUR.
2. **Flathub**, verified apps only, for desktop (GUI) apps.
3. **Homebrew**, `homebrew-core` only, for CLI tools pacman lacks → `Brewfile`.
   - No third-party taps.
   - Never install anything pacman already provides (especially `python`, `pkg-config`, `openssl`, compilers).
   - Homebrew's dirs go at the **end** of `PATH` (see the Homebrew section of `config/zsh/.zshrc`), so pacman's tools always win over Homebrew's copies.
4. **Never the AUR.** User-maintained packages aren't trusted here.

Shell plugins are cloned from their upstream repos by `config/zsh/plugins.zsh`, not packaged.

`install.sh` installs Homebrew itself with its official script into the default prefix, `/home/linuxbrew/.linuxbrew`. Its prerequisites (`base-devel procps-ng curl file git`) are in `packages.txt`.

## First-time setup

On a fresh CachyOS install (choose the KDE Plasma edition in the installer; it installs Plasma and its apps, so `packages.txt` only adds what's chosen on top):

1. **Clone over HTTPS.** The SSH key lives in Bitwarden, which isn't set up yet.
   ```bash
   git clone https://github.com/Solarahawk/cachyos-dotfiles.git ~/dotfiles
   ```
2. **Run the installer.** It asks for your password for pacman, `chsh` and the Homebrew installer.
   ```bash
   cd ~/dotfiles && ./install.sh --dry-run && ./install.sh
   ```
   This installs the pacman packages, sets zsh as login shell, backs up conflicting defaults and links `config/` and `home/`, adds GitHub's SSH host key (after checking its fingerprint), installs Homebrew and the `Brewfile`.
3. **Log out and back in**, so zsh is the login shell. The login manager starts the session through it, so `SSH_AUTH_SOCK` (Bitwarden's agent, set in `config/zsh/.zshenv`) reaches GUI apps as well as terminals.
4. **Bitwarden desktop:** log in, then in Settings turn on **Enable SSH agent** and approval prompts for key use. Check the GitHub key is offered:
   ```bash
   ssh-add -l                # should list "GitHub (Solarahawk)"
   ssh -T git@github.com     # should say "Hi Solarahawk!"
   ```
5. **Switch the repo to SSH:**
   ```bash
   git -C ~/dotfiles remote set-url origin git@github.com:Solarahawk/cachyos-dotfiles.git
   ```
6. **GitHub CLI:** `gh auth login`. Choose SSH, and don't generate a new key (the key is in Bitwarden and already on GitHub).
   Commits are signed with that key (`config/git/config`), so Bitwarden asks to approve each commit. For GitHub to show them as Verified, the key must also be added as a *signing* key (once per GitHub account, not per install):
   ```bash
   gh auth refresh -s admin:ssh_signing_key
   gh ssh-key add ~/.ssh/github-solarahawk.pub --type signing --title "Github - tardis (signing)"
   ```
7. **Bitwarden CLI:** `bw login` (once). Then `load-tokens` in any shell that needs API tokens.
8. **Optional:** `volta install node` if you need Node.js.

## Usage

```bash
./install.sh --dry-run     # preview backups and links, change nothing
./install.sh               # everything in First-time setup step 2
./install.sh --link-only   # only backups and links (e.g. after adding an app folder)
```

Files that would block a link (such as defaults the installer or an app created) are moved to `~/.dotfiles-backup/<timestamp>/`, keeping their paths, before stowing. Empty folders left behind are removed so stow links whole app folders. `~/.ssh` and `~/.local/share/applications` always stay real folders.

To bring an existing app config into the repo instead of replacing it, move its folder into `config/` (it then replaces the live folder on the next `--link-only`).

## HDR in games

Plasma handles HDR itself: turn it on under System Settings → Display & Monitor → High Dynamic Range. Steam launch options live in Steam, not in this repo, so set them per game under Properties → General → Launch Options, with **proton-cachyos-slr** under Compatibility.

The per-game setup under Plasma (a gamescope wrapper, gamemode) is still being worked out and will be written up here. Don't copy the old Hyprland launch line from git history as is: its `--hdr-debug-force-support` flag was a workaround for nested gamescope under Hyprland.

For heavy games on the Radeon 680M, render at a lower resolution and let gamescope scale it to the 3840×2400 panel (for example `-w 1920 -h 1200`, with the game set to 1920×1200).

## Secrets

Never commit tokens. `access-tokens.zsh` and `*.local.zsh` are git-ignored; keep them only on the machine.
