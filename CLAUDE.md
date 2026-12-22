# cachyos-dotfiles

Personal dotfiles for one CachyOS laptop: Hyprland 0.57 (Lua config), Noctalia shell, zsh. Linked with GNU Stow. The goal is that a fresh install can be reproduced from this repo.

[README.md](README.md) has the full layout table, first-time setup and package policy. Read it before touching `install.sh`, packages or the layout, and update it when a change makes it wrong.

## This repo is live

`config/<app>` is linked to `~/.config/<app>` and `home/` to `~`. So:

- Editing a file here changes the running system immediately. So does switching branches, merging or pulling.
- Edit the file in the repo, never replace the link in `~/.config` with a real file.
- After anything that changes `config/hypr` or `config/noctalia`, including git operations, reload both (see Commands). Auto-reload is unreliable.
- A branch with a different folder layout breaks the links while it's checked out.

## Commands

```bash
./install.sh --dry-run      # preview backups and links; changes nothing
./install.sh --link-only    # link a newly added app folder

# Check, then apply
Hyprland --verify-config -c config/hypr/hyprland.lua
noctalia config validate
hyprctl reload && hyprctl configerrors
noctalia msg config-reload

zsh -n config/zsh/.zshrc config/zsh/*.zsh
bash -n install.sh
```

There is no test suite or CI. Run the checks that match the files you changed. Don't run plain `./install.sh`: it installs packages with sudo and changes the login shell.

## Where things go

- **New app config:** move its folder to `config/<app>/`, run `./install.sh --link-only`, add a row to the README table. Only files that can't live in `~/.config` go in `home/`.
- **Hyprland:** one file per topic in `config/hypr/config/`, loaded by `hyprland.lua`. Shared values (default apps, workspace letters) are globals in `variables.lua`. The `hl.*` API is documented by the stubs in `/usr/share/hypr/stubs/hl.meta.lua`; use it, not the old `hyprland.conf` syntax.
- **Keybinds:** `binds.lua`. Search it for the key first, since most Super combinations are taken. Super+letter goes to that letter's workspace (H/J/K/L move focus). Left Alt mimics macOS Cmd: add those with `macShortcut()`, which sends Ctrl+Shift instead of Ctrl to terminals.
- **Noctalia:** `config/noctalia/config.toml`. Changes made in its settings UI go to `~/.local/state/noctalia/settings.toml`, outside the repo; look there if the running shell doesn't match `config.toml`.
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
