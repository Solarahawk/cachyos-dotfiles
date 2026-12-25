# cachyos-dotfiles

Personal dotfiles for one CachyOS laptop: KDE Plasma 6 on Wayland (the gaming-first desktop, from the CachyOS KDE installer), zsh. Linked with GNU Stow. A Sway work session is planned as phase 2. The Hyprland and Noctalia configs from the previous install sit unlinked in `dormant/`. The goal is that a fresh install can be reproduced from this repo.

[README.md](README.md) has the full layout table, first-time setup and package policy. Read it before touching `install.sh`, packages or the layout, and update it when a change makes it wrong.

## This repo is live

`config/<app>` is linked to `~/.config/<app>` and `home/` to `~`. So:

- Editing a file here changes the running system immediately. So does switching branches, merging or pulling.
- Edit the file in the repo, never replace the link in `~/.config` with a real file.
- Plasma's own settings (`kdeglobals`, `kwinrc` and the like) aren't tracked, except `config/kwinoutputconfig.json` (display setup). KWin saves through that link, and brightness changes show as diffs: don't commit those unless asked. Plasma rewrites those files itself, and the planned Sway session will share `~/.config`, so ask before bringing any of them into the repo.
- A branch with a different folder layout breaks the links while it's checked out.

## Commands

```bash
./install.sh --dry-run      # preview backups and links; changes nothing
./install.sh --link-only    # link a newly added app folder

zsh -n config/zsh/.zshrc config/zsh/*.zsh
bash -n install.sh
```

There is no test suite or CI. Run the checks that match the files you changed. Don't run plain `./install.sh`: it installs packages with sudo and changes the login shell.

## Where things go

- **New app config:** move its folder to `config/<app>/`, run `./install.sh --link-only`, add a row to the README table. Only files that can't live in `~/.config` go in `home/`.
- **Plasma:** configured in System Settings, not in the repo, apart from the display setup above.
- **Gaming:** games start through `home/.local/bin/game` (gamescope or Proton's Wayland driver, power profile, gamemode); tune that script rather than per-game Steam launch options. `config/gamemode.ini` holds gamemode's settings. The README's Gaming section is the how-to, `docs/laptop-gaming.md` holds the lessons learned (overheating fault, display settings, BIOS update; read it before gaming work), and `docs/planning/plasma-gaming-mvp.md` records the plan and per-game results.
- **Sway (phase 2, not installed yet):** its config will go in `config/sway/`.
- **Dormant configs:** `dormant/hypr` (Hyprland, Lua config) and `dormant/noctalia` aren't installed or linked; don't edit them for current work. To use one again, `git mv` it into `config/` and run `./install.sh --link-only`. Their keybind scheme (Super+letter workspaces, H/J/K/L focus, Left Alt as macOS Cmd via `macShortcut()` in `binds.lua`) is a reference for Sway.
- **zsh:** environment and PATH in `.zshenv`, everything else in the topic files `.zshrc` sources. Load order matters: zsh-vi-mode resets key bindings, so fzf, atuin and `bindings.zsh` must come after `plugins.zsh`.
- **Themes:** shared ones live in `config/themes/<theme>/<app>/`; app configs link or point there instead of keeping copies.
- **git:** `config/git/config` is the global config, so `git config --global` edits a tracked, public file: never add credentials or credential helpers. Commits are SSH-signed through Bitwarden's agent, which asks the user to approve each signature; a commit waits until they do.

## Packages

pacman, then Flathub (verified GUI apps), then Homebrew core (CLI tools pacman lacks). Never the AUR, AUR helpers, Chaotic-AUR or third-party taps, and don't suggest them.

When a package is installed, add it to the matching section of `packages.txt` or to `Brewfile` without being asked. List only what was chosen, not its dependencies.

## Boundaries

- "How do I…" questions get an answer with the file and snippet, not an edit. Change config or system settings only when asked to.
- This repo is public. Never commit tokens, private keys or machine-local files. Tokens come from Bitwarden through `load-tokens` in `config/zsh/bitwarden.zsh`; private SSH keys stay in Bitwarden's agent.
- Personal machine only: no work accounts, hosts, tokens or tooling.

## Git

- Branch from an up-to-date `main` and merge through a PR; don't commit to `main`.
- Name the branch for the whole area (`feat/top-bar-formatting`), not the first tweak. Never rename a branch with an open PR: GitHub closes the PR.
- Commit subjects are Conventional Commits, scoped by app: `feat(hypr): letter workspaces…`, `fix(install): …`, `docs: …`.
