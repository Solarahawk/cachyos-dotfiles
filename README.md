# cachyos-dotfiles

Dotfiles for CachyOS with Hyprland and the Noctalia shell, managed with [GNU Stow](https://www.gnu.org/software/stow/).

## Layout

Each top-level folder is a stow package laid out like `$HOME`. Stowing it symlinks its files into place.

| Package    | Links to                                         | What it is |
|------------|--------------------------------------------------|------------|
| `zsh`      | `~/.zshenv`, `~/.config/zsh/`                    | zsh config, kept under XDG via `ZDOTDIR` |
| `hypr`     | `~/.config/hypr/`                                | Hyprland (Lua config) |
| `noctalia` | `~/.config/noctalia/`                            | Noctalia shell: bar, wallpaper, theme, idle |
| `steam`    | `~/.local/share/applications/steam.desktop`      | Steam launcher with `GDK_SCALE=2` for the 2x HiDPI screen |
| `ssh`      | `~/.ssh/config`, `~/.ssh/*.pub`                  | SSH host config and public keys; private keys stay in Bitwarden's SSH agent |
| `themes`   | `~/.config/themes/`                              | Custom themes for many apps, starting with Monokai Charcoal Ember; other packages link or point into it |
| `atuin`    | `~/.config/atuin/config.toml`                    | Shell history: daemon-backed fuzzy search, Enter runs the selected command |
| `ghostty`  | `~/.config/ghostty/`                             | Terminal: JetBrains Mono, Monokai Charcoal Ember (dark) / Blueberry Peach (light) |
| `lazygit`  | `~/.config/lazygit/config.yml`                   | Git TUI; theme layered on via `LG_CONFIG_FILE` in `.zshenv` |
| `starship` | `~/.config/starship/`                            | Prompt, bracketed module style; found via `STARSHIP_CONFIG` in `.zshenv` |

Also:

- `packages.txt`: pacman packages to install
- `Brewfile`: Homebrew packages to install (see Package sources)
- `install.sh`: installs packages, sets zsh as login shell, stows every package, runs `brew bundle`

## Package sources

Install from the first source that has the package:

1. **pacman** (Arch + CachyOS repos) → `packages.txt`. Never enable Chaotic-AUR.
2. **Flathub**, verified apps only, for desktop (GUI) apps.
3. **Homebrew**, `homebrew-core` only, for CLI tools pacman lacks → `Brewfile`.
   - No third-party taps.
   - Never install anything pacman already provides (especially `python`, `pkg-config`, `openssl`, compilers).
   - Homebrew's dirs go at the **end** of `PATH` (see the Homebrew section of `zsh/.config/zsh/.zshrc`), so pacman's tools always win over Homebrew's copies.
4. **Never the AUR.** User-maintained packages aren't trusted here.

Shell plugins are cloned from their upstream repos by `zsh/.config/zsh/plugins.zsh`, not packaged.

`install.sh` installs Homebrew itself with its official script into the default prefix, `/home/linuxbrew/.linuxbrew`. Its prerequisites (`base-devel procps-ng curl file git`) are in `packages.txt`.

## First-time setup

On a fresh CachyOS install (Hyprland + Noctalia edition):

1. **Clone over HTTPS.** The SSH key lives in Bitwarden, which isn't set up yet.
   ```bash
   git clone https://github.com/Solarahawk/cachyos-dotfiles.git ~/dotfiles
   ```
2. **Run the installer.** It asks for your password for pacman, `chsh` and the Homebrew installer.
   ```bash
   cd ~/dotfiles && ./install.sh --dry-run && ./install.sh
   ```
   This installs the pacman packages, sets zsh as login shell, backs up conflicting defaults and links every package, adds GitHub's SSH host key (after checking its fingerprint), installs Homebrew and the `Brewfile`.
3. **Log out and back in**, so zsh and Hyprland's `SSH_AUTH_SOCK` take effect.
4. **Bitwarden desktop:** log in, then in Settings turn on **Enable SSH agent** and approval prompts for key use. Check the GitHub key is offered:
   ```bash
   ssh-add -l                # should list "Github - tardis"
   ssh -T git@github.com     # should say "Hi Solarahawk!"
   ```
5. **Switch the repo to SSH:**
   ```bash
   git -C ~/dotfiles remote set-url origin git@github.com:Solarahawk/cachyos-dotfiles.git
   ```
6. **GitHub CLI:** `gh auth login`. Choose SSH, and don't generate a new key (the key is in Bitwarden and already on GitHub).
7. **Bitwarden CLI:** `bw login` (once). Then `load-tokens` in any shell that needs API tokens.
8. **Optional:** `volta install node` if you need Node.js.

## Usage

```bash
./install.sh --dry-run     # preview backups and links, change nothing
./install.sh               # everything in First-time setup step 2
./install.sh --link-only   # only backups and links (e.g. after adding a package)
```

Files that would block a link (such as CachyOS's default `~/.config/hypr` and `~/.config/noctalia`) are moved to `~/.dotfiles-backup/<timestamp>/`, keeping their paths, before stowing. Empty folders left behind are removed so stow links whole folders. `~/.ssh` and `~/.local/share/applications` always stay real folders.

To bring an existing config into the repo instead of replacing it: `stow --adopt <package>`, then check `git diff`.

## Secrets

Never commit tokens. `access-tokens.zsh` and `*.local.zsh` are git-ignored; keep them only on the machine.
