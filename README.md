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

Homebrew itself is installed with its official script (needs `base-devel procps-ng curl file git`):

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

## Usage

Clone to `~/dotfiles`, then:

```bash
./install.sh --dry-run     # preview backups and links, change nothing
./install.sh               # packages, login shell, backups, links, Homebrew packages
./install.sh --link-only   # only backups and links (e.g. after adding a package)
```

Files that would block a link (such as CachyOS's default `~/.config/hypr` and `~/.config/noctalia`) are moved to `~/.dotfiles-backup/<timestamp>/`, keeping their paths, before stowing. Empty folders left behind are removed so stow links whole folders. `~/.ssh` and `~/.local/share/applications` always stay real folders.

To bring an existing config into the repo instead of replacing it: `stow --adopt <package>`, then check `git diff`.

## Secrets

Never commit tokens. `access-tokens.zsh` and `*.local.zsh` are git-ignored; keep them only on the machine.
