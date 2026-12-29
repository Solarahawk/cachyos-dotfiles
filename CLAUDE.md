# cachyos-dotfiles

Personal dotfiles for one CachyOS laptop (Acer Swift Edge 16, 3840×2400 panel): MangoWM on Wayland (from the CachyOS installer's Mango option; DMS's greeter on greetd replaced its SDDM login) with the DMS shell (Dux Modular Shell, formerly DankMaterialShell; package `dux-shell`, command `dms`) in place of the installer's Noctalia, one desktop for everyday use, work and gaming; zsh. Linked with GNU Stow. The previous install was KDE Plasma; the Hyprland and Noctalia configs from the one before sit unlinked in `dormant/`. The goal is that a fresh install can be reproduced from this repo.

[README.md](README.md) has the full layout table, first-time setup and package policy. Read it before touching `install.sh`, packages or the layout, and update it when a change makes it wrong.

## This repo is live

`config/<app>` is linked to `~/.config/<app>` and `home/` to `~`. So:

- Editing a file here changes the running system immediately. So does switching branches, merging or pulling.
- Edit the file in the repo, never replace the link in `~/.config` with a real file.
- MangoWM reads `config/mango/` live: Super+R (or `mmsg dispatch reload_config`) applies an edit, monitor rules included. A bad edit can break key bindings or the display, so change one file at a time and never break the Super+R binding itself.
- `config/dms/` (DMS's settings) is linked as a whole folder, because DMS saves `settings.json` by replacing it. Other apps CachyOS set up (qt6ct, gtk, `kdeglobals` for Dolphin) aren't tracked yet; some rewrite their own files, so ask before bringing one into the repo. `config/kwinoutputconfig.json` is left from Plasma and unused.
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
- **MangoWM:** `config/mango/config.conf` sources the topic files in `config/mango/cfg/` (keybinds, appearance, layout, input, env, autostart, rules, misc), then the files DMS's Settings app writes in `config/mango/dms/` (outputs, input, layout, windowrules). DMS owns those: display and scale (`dms/outputs.conf`, scale 2), mouse and touchpad, gaps, borders and its window rules are changed in its Settings pages, not by hand, and never duplicated in `cfg/`. Put every other setting in its topic file. DMS panels are bound through `dms ipc call …` in `cfg/keybinds.conf`; DMS's `dms/binds.conf` isn't sourced. Never run `dms setup` (it rewrites `config.conf`). `mango -c config/mango/config.conf -p` checks the config (it prints errors but always exits 0). Check option names against the [MangoWM docs](https://mangowm.github.io/docs/wm/) rather than memory; the README's MangoWM section lists the files. CachyOS's untouched defaults are in `/etc/skel/.config/mango` for comparison.
- **Gaming:** games start through `home/.local/bin/game` (gamescope or Proton's Wayland driver, power profile, gamemode); tune that script rather than per-game Steam launch options. `config/gamemode.ini` holds gamemode's settings. The README's Gaming section is the how-to, `docs/laptop-gaming.md` holds the lessons learned (overheating fault, display settings, BIOS update; read it before gaming work), and `docs/planning/plasma-gaming-mvp.md` records the plan and per-game results, all tested under Plasma. The launcher reads the panel mode with `wlr-randr --json`.
- **Dormant configs:** `dormant/hypr` (Hyprland, Lua config) and `dormant/noctalia` (an older Noctalia version's config) aren't installed or linked; don't edit them for current work. To use one again, `git mv` it into `config/` and run `./install.sh --link-only`. Their keybind scheme (Super+letter workspaces, H/J/K/L focus, Left Alt as macOS Cmd via `macShortcut()` in `dormant/hypr/config/binds.lua`) is the reference for MangoWM's bindings.
- **zsh:** environment and PATH in `.zshenv` (the desktop session doesn't run zsh: what GUI apps need is repeated in POSIX sh in `home/.profile`, which greetd sources), everything else in the topic files `.zshrc` sources. Load order matters: zsh-vi-mode resets key bindings, so fzf, atuin and `bindings.zsh` must come after `plugins.zsh`.
- **Themes:** shared ones live in `config/themes/<theme>/<app>/`; app configs link or point there instead of keeping copies.
- **git:** `config/git/config` is the global config, so `git config --global` edits a tracked, public file: never add credentials or credential helpers. Commits are SSH-signed with a key KeePassXC loads into OpenSSH's agent while its database is unlocked; when it's locked, signing fails and the user has to unlock it.

## Packages

pacman, then Flathub (verified GUI apps), then Homebrew core (CLI tools pacman lacks). Never the AUR, AUR helpers, Chaotic-AUR or third-party taps, and don't suggest them.

When a package is installed, add it to the matching section of `packages.txt` or to `Brewfile` without being asked. List only what was chosen, not its dependencies.

## Boundaries

- "How do I…" questions get an answer with the file and snippet, not an edit. Change config or system settings only when asked to.
- This repo is public. Never commit tokens, private keys or machine-local files. Tokens come from the KeePassXC database through `load-tokens` in `config/zsh/tokens.zsh`; the private SSH key is kept in the KeePassXC database, never on disk in the repo.
- Personal machine only: no work accounts, hosts, tokens or tooling.

## Git

- Branch from an up-to-date `main` and merge through a PR; don't commit to `main`.
- Name the branch for the whole area (`feat/top-bar-formatting`), not the first tweak. Never rename a branch with an open PR: GitHub closes the PR.
- Commit subjects are Conventional Commits, scoped by app: `feat(mango): letter workspaces…`, `fix(install): …`, `docs: …`.
