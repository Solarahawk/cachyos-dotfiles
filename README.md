# cachyos-dotfiles

Dotfiles for CachyOS with MangoWM, managed with [GNU Stow](https://www.gnu.org/software/stow/).

- **Now:** [MangoWM](https://mangowm.github.io/docs/wm/) (a tiling Wayland compositor based on dwl) with [DMS](https://duxlabs.dev/docs/dms/) (Dux Modular Shell, formerly DankMaterialShell: launcher, notifications, lock screen, control center; package `dux-shell`, command `dms`), and [Waybar](https://github.com/Alexays/Waybar) as the top bar in place of DMS's own. MangoWM came from the CachyOS installer's Mango option, which installs Noctalia as the shell; the repo replaces it with DMS. The login screen is DMS's greeter on greetd, in place of the installer's SDDM (see [Login screen](#login-screen)). One desktop for everyday use, work and gaming. Its config is `config/mango/`.
- **Previous installs:** KDE Plasma, whose display file `config/kwinoutputconfig.json` is still in the repo but unused; before that Hyprland and Noctalia, whose configs are kept, unlinked, in `dormant/`.

## Layout

Two folders are linked with stow. Each one mirrors the folder it's linked into:

- **`config/` → `~/.config`**: each folder inside is that app's `~/.config/<app>` folder, linked as a whole. Apps that keep a single file directly in `~/.config` get that file linked instead.
- **`home/` → `~`**: the few files that live outside `~/.config`.

Other folders in `~/.config` are left alone; only what's in the repo is linked. To track another app, move its folder into `config/` and run `./install.sh --link-only`.

| Path in repo | Linked as | What it is |
|---|---|---|
| `config/zsh/` | `~/.config/zsh/` | zsh config, kept under XDG via `ZDOTDIR` |
| `home/.zshenv` | `~/.zshenv` | Points zsh at `~/.config/zsh` (the only zsh file in `~`) |
| `home/.profile` | `~/.profile` | Desktop session environment: greetd sources it with `/bin/sh` before starting MangoWM. Sets `SSH_AUTH_SOCK` (OpenSSH's agent, `ssh-agent.socket`) and adds `~/.local/bin` to `PATH`; keep it in step with `config/zsh/.zshenv` |
| `config/themes/` | `~/.config/themes/` | Custom themes for many apps, starting with Monokai Charcoal Ember; other configs link or point into it |
| `config/atuin/` | `~/.config/atuin/` | Shell history: daemon-backed fuzzy search, Enter runs the selected command |
| `config/ghostty/` | `~/.config/ghostty/` | Terminal: JetBrains Mono, Monokai Charcoal Ember (dark) / Blueberry Peach (light). Ghostty isn't installed now: kitty is the terminal |
| `config/kitty/` | `~/.config/kitty/` | Terminal (the one in use, as a single window: tmux or herdr inside it for splits). MangoWM starts it at login and a rule in `config/mango/cfg/rules.conf` puts it on tag X, without switching the view there; tag X's gapless monocle layout makes it fill the screen below Waybar with no border, gap or rounded corners. JetBrains Mono 11, no padding, Monokai Charcoal Ember, pulled in from `config/themes/` with a relative `include`. Edit `kitty.conf` by hand: `kitten themes` rewrites it |
| `config/git/` | `~/.config/git/` | Git identity, `init.defaultBranch`, and commit signing with the GitHub SSH key that KeePassXC loads into the agent (`allowed_signers` lets `git log --show-signature` check them). A `~/.gitconfig` would override it, so don't keep one |
| `config/lazygit/` | `~/.config/lazygit/` | Git TUI; theme layered on via `LG_CONFIG_FILE` in `config/zsh/.zshenv` |
| `config/starship/` | `~/.config/starship/` | Prompt, bracketed module style; found via `STARSHIP_CONFIG` in `config/zsh/.zshenv` |
| `home/.ssh/` | `~/.ssh/config`, `~/.ssh/*.pub` | SSH host config and public keys; the private key is kept in the KeePassXC database ([SSH key](#ssh-key)) |
| `config/kwinoutputconfig.json` | `~/.config/kwinoutputconfig.json` | Left from the Plasma install: Plasma's display setup (1920×1200, scale 1, HDR off). Unused under MangoWM, which sets the display in `config/mango/dms/outputs.conf` |
| `config/mango/` | `~/.config/mango/` | MangoWM compositor (see MangoWM), starting from the CachyOS defaults; `config.conf` sources the topic files in `cfg/`, then the files DMS writes in `dms/` |
| `config/waybar/` | `~/.config/waybar/` | Top bar, in place of DMS's (turned off in DMS's settings): MangoWM tags labelled with their keys on the left; tray, CPU, memory, battery, a button that opens DMS's notifications, and a 12-hour clock on the right (the launcher is Super+Space, the control center Super+A). Started from `config/mango/cfg/autostart.conf`; it reloads itself when a file here changes |
| `config/dms/` | `~/.config/dms/` | DMS shell settings, written by its Settings app (Super+,): bar (turned off: Waybar is the bar), dock, theme (a custom theme, Monokai Charcoal Ember, from `config/themes/monokai-charcoal-ember/dms/theme.json`, chosen under Theme & Colors → Custom: this turns off wallpaper colors, and DMS reloads the theme when the file changes), radius and motion, idle and suspend timeouts, launcher plugin triggers. The whole folder is linked because DMS saves `settings.json` by replacing it; its first-launch markers are git-ignored. Wallpaper and launcher history stay in `~/.local/state/dms/session.json`, untracked |
| `config/gamemode.ini` | `~/.config/gamemode.ini` | gamemode while a game runs: higher priority, GPU clocks and CPU governor left on automatic (see Gaming) |
| `home/.local/bin/game` | `~/.local/bin/game` | Game launcher used in Steam launch options (see Gaming) |
| `home/.local/bin/mac-shortcut` | `~/.local/bin/mac-shortcut` | Sends Ctrl+key (Ctrl+Shift+key in terminals) to the focused window with `wtype`; MangoWM's Alt shortcuts call it (see MangoWM) |
| `home/.local/bin/dms-qt-colors` | `~/.local/bin/dms-qt-colors` | Points qt6ct, Dolphin and `kdeglobals` at the colors DMS generates from its theme; run after DMS's "Apply Qt colors" (see Theme) |
| `home/.local/bin/mango-prev-tag` | `~/.local/bin/mango-prev-tag` | Goes back to the previous MangoWM tag; Super+Tab calls it (see MangoWM) |
| `home/.local/bin/power-log` | `~/.local/bin/power-log` | Records heat and power readings, to diagnose sudden power-offs (see Gaming) |
| `home/.local/bin/secrets-to-keepassxc` | `~/.local/bin/secrets-to-keepassxc` | One-time move of GNOME Keyring's items into KeePassXC's Secret Service; `--list` shows the provider and its items (see [Secret Service](#secret-service)) |
| `home/.local/share/dbus-1/services/org.freedesktop.secrets.service` | `~/.local/share/dbus-1/services/…` | Makes D-Bus start KeePassXC, not GNOME Keyring, when an app asks for the Secret Service. Only the file is linked; the folders stay real |
| `home/.local/bin/kdbx-sync` | `~/.local/bin/kdbx-sync` | Syncs the KeePassXC databases in `~/KeePassXC` with Google Drive both ways, with rclone bisync (see [KeePassXC sync](#keepassxc-sync)) |
| `config/systemd/user/` | `~/.config/systemd/user/…` | User services: `kdbx-sync.path` and `kdbx-sync.timer` run `kdbx-sync` when the database changes and every 5 minutes. Only the unit files are linked: `~/.config/systemd/user` stays a real folder, because `systemctl --user enable` and `mask` write their links there |
| `home/.local/share/applications/com.anthropic.Claude.desktop`, `Mailspring.desktop` | `~/.local/share/applications/…` | Launcher overrides that start Claude Desktop and Mailspring with `--password-store=gnome-libsecret`, so they keep secrets in the Secret Service (KeePassXC): Electron doesn't recognize `XDG_CURRENT_DESKTOP=mango` and otherwise stores them unencrypted. Terminal launches get the flag from aliases in `config/zsh/aliases.zsh`. Claude Desktop rewrites the file whenever its text contains `X-Claude-Generated=true`, even in a comment, and its write renames a temp file over the stow link. So keep that string out of the override, or `./install.sh --dry-run` will show a file to back up. Claude generates its actions from `/usr/share/applications/com.anthropic.Claude.desktop` and its own settings (Show Main Window appears only in some setups). Copy new actions in by hand after an update |
| `config/obsidian/user-flags.conf` | `~/.config/obsidian/user-flags.conf` | The same flag for Obsidian, read by its launcher script. `~/.config/obsidian` holds Obsidian's app data, so it stays a real folder and only this file is linked |

Also:

- `packages.txt`: pacman packages to install
- `Brewfile`: Homebrew packages to install (see Package sources)
- `install.sh`: installs packages, sets zsh as login shell, adds you to the `gamemode` group, stops the Steam session from taking over autologin, links `config/` and `home/`, sets up the login screen, turns off Bluetooth ERTM for the Xbox controller, runs `brew bundle`
- `system/`: files for `/etc` that `install.sh` copies (not links), because they're read by root or the greeter: `greetd/mango.conf` and `pam.d/greetd` (see Login screen), and `modprobe.d/bluetooth.conf` (see Gaming: Xbox controller)
- `docs/laptop-gaming.md`: what we learned about gaming on this laptop, including its overheating fault
- `docs/planning/`: plans and test logs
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

On a fresh CachyOS install (choose Mango as the desktop in the installer; it installs MangoWM, Noctalia, SDDM and their apps, and copies CachyOS's default MangoWM config into `~/.config/mango`, which step 2 backs up and replaces with the link. `packages.txt` adds DMS and what's chosen on top; [Switching from Noctalia](#switching-from-noctalia) removes Noctalia afterwards):

1. **Clone over HTTPS.** The SSH key lives in the KeePassXC database, which isn't set up yet.
   ```bash
   git clone https://github.com/Solarahawk/cachyos-dotfiles.git ~/dotfiles
   ```
2. **Run the installer.** It asks for your password for pacman, `chsh`, the login screen setup and the Homebrew installer.
   ```bash
   cd ~/dotfiles && ./install.sh --dry-run && ./install.sh
   ```
   This installs the pacman packages, sets zsh as login shell, adds you to the `gamemode` group (so gamemode can raise a game's priority), masks `cachyos-gamescope-autologin.service` (so the login screen keeps your session choice instead of switching to the Steam session), backs up conflicting defaults and links `config/` and `home/`, switches the login screen from SDDM to DMS's greeter, adds GitHub's SSH host key (after checking its fingerprint), enables OpenSSH's agent socket and the KeePassXC sync units, masks GNOME Keyring's socket (KeePassXC provides the Secret Service), installs Homebrew and the `Brewfile`.
3. **Reboot**, so the new login screen starts and zsh is the login shell. greetd sources `~/.profile` (`home/.profile`) with `/bin/sh` before starting MangoWM, since the session doesn't start through zsh. That puts `SSH_AUTH_SOCK` (OpenSSH's agent) and `~/.local/bin` in the desktop's environment, so GUI apps, MangoWM's Alt shortcuts and Steam's `game` launcher get them. Terminals get them from `config/zsh/.zshenv`.
4. **KeePassXC and the SSH key:** download the database from `KeePassXC/current/` on drive.google.com into `~/KeePassXC/` (mode 700) and open it in KeePassXC. In **Tools → Settings → SSH Agent**, turn on **Enable SSH Agent integration**; the **GitHub SSH key** entry then adds the key whenever the database unlocks. In **Tools → Settings → Secret Service Integration**, turn on the integration; the database already exposes the group where apps keep their secrets ([Secret Service](#secret-service)). Check it:
   ```bash
   ssh-add -l                # should list "Github - tardis"
   ssh -T git@github.com     # should say "Hi Solarahawk!"
   ```
   Then reconnect the sync ([KeePassXC sync](#keepassxc-sync), steps 2–4; the OAuth client already exists).
5. **Switch the repo to SSH:**
   ```bash
   git -C ~/dotfiles remote set-url origin git@github.com:Solarahawk/cachyos-dotfiles.git
   ```
6. **GitHub CLI:** `gh auth login`. Choose SSH, and don't generate a new key (the key is in KeePassXC and already on GitHub, as both an authentication and a signing key).
   Commits are signed with that key (`config/git/config`), so they need the database unlocked.
7. **API tokens:** run `load-tokens` in any shell that needs them; it asks for the database password ([API tokens](#api-tokens)).

## Usage

```bash
./install.sh --dry-run     # preview backups and links, change nothing
./install.sh               # everything in First-time setup step 2
./install.sh --link-only   # only backups and links (e.g. after adding an app folder)
```

Files that would block a link (such as defaults the installer or an app created) are moved to `~/.dotfiles-backup/<timestamp>/`, keeping their paths, before stowing. Empty folders left behind are removed so stow links whole app folders. `~/.ssh`, `~/.local/bin`, `~/.local/share/applications` and `~/.config/obsidian` always stay real folders.

To bring an existing app config into the repo instead of replacing it, move its folder into `config/` (it then replaces the live folder on the next `--link-only`).

## MangoWM

`config/mango/config.conf` sources the topic files in `config/mango/cfg/`, then the files DMS's Settings app writes in `config/mango/dms/`. The topic files started as CachyOS's defaults (from `cachyos-mango-noctalia`, which keeps its copy in `/etc/skel/.config/mango`); the keybinds are DMS's stock MangoWM binds.

| File | What it sets |
|---|---|
| `keybinds.conf` | Key, mouse, touchpad-gesture bindings: started from DMS's stock set (what `dms setup` writes), remapped with no app-launch keys, letter tags and macOS-style Alt shortcuts. DMS panels open through `dms ipc call …` |
| `appearance.conf` | Colors, cursor, blur, shadows, animations |
| `layout.conf` | Layout per tag (MangoWM's workspaces: dwindle, except monocle on tag X for kitty) and scroller, master-stack and monocle settings (monocle has no gaps, border or corner radius) |
| `input.conf`, `env.conf`, `autostart.conf`, `rules.conf`, `misc.conf` | Keyboard and pointer, environment variables, startup programs (`dms run`, `waybar`, `keepassxc`, `kitty`), window and layer rules (Steam's dialogs float; kitty opens on tag X with no border, corner radius or shadow, without switching the view there), everything else |
| `dms/outputs.conf` | DMS's Displays page: the panel at 3840×2400, scale 2, so the desktop is laid out like 1920×1200 with sharp text. At scale 1 everything is half size |
| `dms/input.conf` | DMS's mouse and touchpad settings: flat mouse acceleration, natural scrolling, tap to click, two-finger scroll, clickfinger |
| `dms/layout.conf` | DMS's compositor settings: gaps, border width and radius, and no animation for DMS's own layers |
| `dms/windowrules.conf` | DMS's window rules: its own windows (Settings and so on) float |
| `dms/cursor.conf` | DMS's cursor size (24). Not sourced: `cfg/appearance.conf` sets the cursor theme and size |

- **Apply changes:** Super+R reloads the config, monitor rules included. No logout needed.
- **Keybinds:** Super+Shift+/ opens DMS's cheat sheet, which reads `keybinds.conf` and shows the comment above each bind as its description. Super+Space launcher, Super+A control center, Super+V clipboard, Super+, settings, Super+Alt+L lock, Print screenshot, Super+Ctrl+X power menu. No key opens a specific app: use the launcher.
- **Tags:** MangoWM has 9 tags (its workspaces). Super+1 and Super+2 view tags 1–2, and Super+Q/W/X/C/B/N/M view tags 3–9; add Shift to move the focused window there. Waybar labels each tag with its key (1 2 Q W X C B N M) through `format-icons` in `config/waybar/config.jsonc`; change those labels with the bindings. It shows only tags that have windows, plus the one you're viewing (`hide-empty`). Super+Tab, or the key of the tag you're already on, goes back to the previous tag: `view_current_to_back` in `misc.conf` makes viewing the current tag go back, and MangoWM has no dispatch for it, so Super+Tab runs `mango-prev-tag`, which views the current tag again.
- **DMS and this config:** the `dms/` files belong to DMS: change them from its Settings pages, not by hand (it overwrites them), and commit what it writes. They're sourced last, so they win over the topic files; keep a setting in one place only. When a Settings page shows a setup banner, accepting it backs up `config.conf` (the `*.backup*` copies are git-ignored) and appends one `source=./dms/…` line. Keybinds stay in `cfg/keybinds.conf`; DMS's `dms/binds.conf` isn't sourced. Don't run `dms setup`: it rewrites the whole `config.conf`.
- **macOS-style shortcuts:** left Alt works as Cmd. Alt+C/V/X copy, paste and cut, Alt+A select all, Alt+Z undo, Alt+Shift+Z redo, Alt+S save, Alt+F find, Alt+T/W new and close tab, Alt+N new window, and Alt+Q closes the focused window (MangoWM's `killclient`, not a sent key). Each bind runs `mac-shortcut`, which types Ctrl+key with `wtype`; in terminals (alacritty, kitty, foot, Ghostty, WezTerm) it types Ctrl+Shift+key, so Ctrl+C still interrupts. MangoWM has no built-in way to send a key combo to a window, which is why it goes through the script. These Alt keys never reach apps, so a terminal's Alt+F/Alt+B word movement is gone too.
- **Inspect the running compositor:** `mmsg get all-monitors`, `mmsg get all-clients`. `wlr-randr` lists the panel's modes.
- **Reference:** [MangoWM docs](https://mangowm.github.io/docs/wm/). The dormant Hyprland keybind scheme (Super+letter workspaces, H/J/K/L focus, Left Alt as macOS Cmd via `macShortcut()` in `dormant/hypr/config/binds.lua`) is the model for customizing the bindings.
- The old Noctalia config in `dormant/noctalia/` is from an earlier Noctalia version.

### Theme

The desktop uses Monokai Charcoal Ember, not colors from the wallpaper:

- **DMS:** the custom theme `config/themes/monokai-charcoal-ember/dms/theme.json`, chosen under Settings → Theme & Colors → Custom. DMS reloads it when the file changes. `dms-greeter sync` passes it on to the login screen.
- **MangoWM:** border and root colors in `cfg/appearance.conf`. DMS's `dms/colors.conf` isn't sourced.
- **Waybar:** `config/waybar/style.css`, with the same surfaces and corner radii as DMS's panels. Waybar doesn't reload its style by itself: run `pkill -USR2 waybar` after an edit.
- **GTK and Qt apps:** DMS generates their colors from its theme (`dank-colors.css` in `~/.config/gtk-3.0` and `gtk-4.0`, a qt6ct palette in `~/.config/qt6ct/colors/matugen.conf`, and a `DankMatugen` KDE color scheme), and regenerates them whenever the theme changes. On a fresh install, press **Apply GTK colors** and **Apply Qt colors** once in DMS's Settings (the GTK & Qt card), then run `dms-qt-colors`. DMS's Qt button points qt6ct at the KDE scheme, which plain qt6ct can't read (only the AUR's qt6ct-kde can), so Qt apps came out light with unreadable text. The script points qt6ct at DMS's qt6ct palette instead, removes Dolphin's own color scheme setting so it follows `kdeglobals`, and copies the scheme's colors into `kdeglobals`. Press the Qt button again and the script must run again. Qt apps read qt6ct only with `QT_QPA_PLATFORMTHEME=qt6ct`, set in `home/.profile`. These generated files aren't tracked, because DMS rewrites them.

### Login screen

DMS's greeter (`dux-greeter`, command `dms-greeter`) replaces SDDM: a [greetd](https://github.com/kennylevinsen/greetd) login screen that looks like DMS's lock screen and uses its theme and wallpaper. `install.sh` sets it up; by hand it's:

1. `dms-greeter enable`: points `/etc/greetd/config.toml` at the greeter, gives the `greeter` user read access to DMS's config, disables SDDM and enables greetd. It backs up the old config next to it.
2. Copy `system/greetd/mango.conf` to `/etc/greetd/mango.conf` with `@HOME@` replaced by your home folder, and add `-C /etc/greetd/mango.conf` to the `command` line in `/etc/greetd/config.toml`. Without it the greeter's MangoWM starts with the system default config (`/etc/mango/config.conf`): scale 1, so the greeter is half size, plus that config's launcher bindings. This file sources DMS's `dms/outputs.conf` and `dms/input.conf`, so the greeter follows the Displays and touchpad settings. `dms-greeter sync` keeps the `-C` when it rewrites the command.
3. Copy `system/pam.d/greetd` to `/etc/pam.d/greetd`. It's greetd's stock file, without the `pam_gnome_keyring` lines SDDM has: KeePassXC holds the secrets, and those lines would start and unlock GNOME Keyring at login. Compare it with any `.pacnew` pacman leaves after a greetd update.
4. `dms-greeter sync`: links the greeter to your DMS theme, wallpaper, keyboard layout and locale. Greeter options are in DMS under Settings → Greeter.

The desktop session doesn't start through zsh, so its environment comes from `home/.profile` (see First-time setup step 3). greetd reads its config at start, so reboot to see a change. If the greeter fails, Ctrl+Alt+F2 gives a text login, and `sudo systemctl disable greetd && sudo systemctl enable sddm` brings SDDM back.

### Switching from Noctalia

The installer's `cachyos-mango-noctalia` requires Noctalia. Once DMS is installed (`./install.sh` or `sudo pacman -S dux-shell`) and running, mark the packages it pulled in that `packages.txt` keeps as explicitly installed, so removing it doesn't take them along, then remove it:

```bash
sudo pacman -D --asexplicit mangowm wlr-randr wl-clipboard xdg-desktop-portal-wlr xdg-desktop-portal-gtk gnome-keyring dolphin breeze qt6ct adw-gtk-theme capitaine-cursors cachyos-alacritty-config noto-fonts noto-fonts-emoji
sudo pacman -Rns cachyos-mango-noctalia noctalia gpu-screen-recorder
```

`~/.config/noctalia/` can be deleted afterwards.

## Gaming

**Start with [docs/laptop-gaming.md](docs/laptop-gaming.md):** what works on this laptop, its overheating fault, display settings and the BIOS update. The original plan and full test log are in [docs/planning/plasma-gaming-mvp.md](docs/planning/plasma-gaming-mvp.md).

**Display:** play at 1920×1200, scale 1, with HDR off. Under Plasma, the desktop at 3840×2400 nearly filled the GPU's 512 MiB of video memory and games crashed; MangoWM's use hasn't been measured yet. The desktop stays at 3840×2400, scale 2 (`config/mango/dms/outputs.conf`). The `wlr-randr` commands to switch for a game and back are in the doc above.

**Steam:** in each game's Properties, set Compatibility to **proton-cachyos-slr** and General → Launch Options to:

```
~/.local/bin/game %command%
```

That runs the game in gamescope at 1920×1200, scaled exactly 2× to the panel's 3840×2400, with HDR if the desktop has it on, the MangoHud overlay and gamemode, while holding the performance power profile. It also resets the game to normal CPU and I/O priority: CachyOS's ananicy-cpp runs Steam at nice 16 with idle I/O, and games without an ananicy rule inherit that. Options go before `%command%`.

**Panel mode:** the launcher reads the panel's current mode with `wlr-randr --json` and sizes gamescope's output to it, so switch the panel to 1920×1200 before starting a game and gamescope follows. A 1920×1200 game on a 1920×1200 panel is shown 1:1; a render size that doesn't divide the panel evenly is scaled with FSR. If the lookup fails it assumes 3840×2400.

| Option | Effect |
|---|---|
| `--native` | No gamescope: Proton's Wayland driver (`PROTON_ENABLE_WAYLAND=1`) and the desktop's own HDR. Try this when gamescope has mouse, overlay or controller problems |
| `--fps 30` | Cap the frame rate. Keeps pacing even on this 60 Hz screen with no VRR |
| `--size 1280x800` | Render size in gamescope mode. Sizes that divide the panel evenly scale by whole pixels; others scale with FSR |
| `--grab-cursor` | Keep the mouse locked inside gamescope, for games whose camera spins or escapes the window |

HDR hasn't been tried under MangoWM, so assume SDR for now: MangoWM's docs say HDR needs its `wl-only` branch and the Vulkan renderer (`mmsg get all-monitors` shows `is_hdr`). Under Plasma, HDR was turned on in the desktop and then in the game's own settings. proton-cachyos turns DXVK's HDR on by itself; there's no `PROTON_ENABLE_HDR` to set. Don't copy the old Hyprland launch line from git history: its `--hdr-debug-force-support` was a workaround for nested gamescope under Hyprland.

**Heat cutoff:** `game` force-closes the game if the CPU or GPU reaches 98 °C and shows a notification, because this laptop cuts its own power at around 120 °C. Unsaved progress is lost. `journalctl -t game-heat-guard` lists past cutoffs.

**Sudden power-offs:** run `power-log` in a terminal before starting the game. It saves temperature, GPU and battery readings to `~/.local/state/power-log/` every second, forcing each line to disk so the log survives the cut. After restarting, `power-log --last` shows the final readings.

**CPU scheduler:** `scx_lavd`, started by `scx_loader`. Its config lives in `/etc`, which stow can't link, so write it once per install:

```bash
sudo tee /etc/scx_loader.toml >/dev/null <<'EOF'
default_sched = "scx_lavd"
default_mode = "Auto"
EOF
sudo systemctl enable --now scx_loader.service
```

`Auto` lets lavd balance speed and battery by itself. Check it's running with `scxctl get`.

**Xbox controller over Bluetooth:** the Xbox One S controller (045E:02FD, firmware 9.03) needs Bluetooth's ERTM turned off. With it on, the laptop's MediaTek MT7922 garbles the controller's HID descriptor: it pairs and shows as connected, but no gamepad appears (no `/dev/input/js*`), so Steam can't see it, and `journalctl -k` shows `unbalanced collection at end of report description`. `install.sh` copies `system/modprobe.d/bluetooth.conf` to `/etc/modprobe.d/`, which takes effect at boot (`cat /sys/module/bluetooth/parameters/disable_ertm` prints `Y`). To fix it without rebooting, `echo Y | sudo tee /sys/module/bluetooth/parameters/disable_ertm`, then remove the controller (`bluetoothctl remove <address>`) and pair it again: the setting only applies to new connections. It's global and an undocumented kernel toggle, so suspect it first if another Bluetooth device misbehaves. Source: the ArchWiki's [Gamepad: ERTM](https://wiki.archlinux.org/title/Gamepad#ERTM).

## Secrets

Never commit tokens. `access-tokens.zsh` and `*.local.zsh` are git-ignored; keep them only on the machine.

### API tokens

`load-tokens` (in `config/zsh/tokens.zsh`) exports API tokens into the current shell, on demand rather than at every shell start. It asks for the KeePassXC master password and reads each token with `keepassxc-cli` from the database file, so the KeePassXC window needn't be open. Each token is an entry in the database's **Tokens** group, titled after its variable (such as `GITHUB_MCP_PAT`), with the token as its password. Keep that group out of the one exposed to the Secret Service, which any program in the session can read without asking.

```bash
load-tokens                  # every name in KDBX_TOKENS
load-tokens GITHUB_MCP_PAT   # just these
```

To add a token, create its entry in **Tokens** and add its name to `KDBX_TOKENS` in `tokens.zsh`. `KDBX_DATABASE` points at `~/KeePassXC/Passwords.kdbx`. Each token takes about a second, since `keepassxc-cli` opens the database once per entry.

### Secret Service

KeePassXC provides the Secret Service (`org.freedesktop.secrets`), where `gh`, Brave, Claude Desktop and other apps using libsecret keep their secrets. It replaced GNOME Keyring:

- `home/.local/share/dbus-1/services/org.freedesktop.secrets.service` makes D-Bus start KeePassXC when an app asks and nothing provides it; `gnome-keyring-daemon.socket` is masked, and `system/pam.d/greetd` no longer starts GNOME Keyring at login.
- `exec_once = keepassxc` in `config/mango/cfg/autostart.conf` opens KeePassXC at login, which asks for the database password. Until it's unlocked, apps that need a secret wait or fail.
- KeePassXC has to keep running with the database unlocked; its window doesn't. In **Tools → Settings → General → User Interface**, **Show a system tray icon** (Waybar's tray shows it) and **Hide window to system tray instead of app exit** are on, so closing the window leaves it running. If KeePassXC does quit, the next app that asks for a secret makes D-Bus start it again, and it asks for the password.
- KeePassXC's default locks the database when the screen locks or the lid closes (**Tools → Settings → Security**). While it's locked, apps that already read their key keep running, new secret requests ask you to unlock, and the SSH key is out of the agent, so SSH and commit signing wait for the unlock.
- In KeePassXC, **Tools → Settings → Secret Service Integration** is on, and **Database → Database Settings → Secret Service Integration** exposes only the group that holds app secrets, since any program in the session can read what's exposed. Keep website passwords out of that group.
- On that settings page, **Confirm when passwords are retrieved by clients** and **Show notification when passwords are retrieved by clients** are off. KeePassXC remembers an approval only for the process that asked, and `gh` is a new process on every call: lazygit and Claude Desktop run it constantly, so each call would open a dialog or a notification. With them off, KeePassXC hands out exposed secrets without asking, as GNOME Keyring did. KeePassXC keeps these settings in `~/.config/keepassxc/keepassxc.ini`, which isn't tracked (it also holds KeeShare's private key).

`secrets-to-keepassxc` moved GNOME Keyring's items over with their labels, attributes and secrets, and checked each one. GNOME Keyring's own file, `~/.local/share/keyrings/login.keyring`, was left as it was. To go back: turn off KeePassXC's integration, remove the D-Bus override's link, `systemctl --user unmask gnome-keyring-daemon.socket`, and restore the two `pam_gnome_keyring` lines.

The XDG Secret portal (for sandboxed apps) still points at GNOME Keyring in `~/.config/xdg-desktop-portal/mango-portals.conf`. KeePassXC doesn't provide that portal, and oo7's portal can't be installed beside `gnome-keyring`, which `bitwarden` needs.

### SSH key

One ed25519 key, `~/.ssh/github-solarahawk`, signs into GitHub and signs commits. Its passphrase and the private key (as an attachment) are in the **GitHub SSH key** entry of the KeePassXC database, whose SSH Agent settings add it to OpenSSH's agent (`ssh-agent.socket`) when the database unlocks and remove it when it locks. `home/.ssh/config` and `config/git/config` point at the public half, `home/.ssh/github-solarahawk.pub`.

To replace the key:

1. `ssh-keygen -t ed25519 -a 100 -C "Github - tardis" -f ~/.ssh/github-solarahawk` (remove the `~/.ssh/github-solarahawk.pub` link first, so the new public key doesn't overwrite the repo's through it), with a passphrase generated in that KeePassXC entry.
2. Move the new `.pub` over `home/.ssh/github-solarahawk.pub`, run `./install.sh --link-only`, and add its line to `config/git/allowed_signers` (keep the old lines so older commits still verify).
3. Attach the private key to the entry and point its SSH Agent settings at the attachment.
4. On github.com/settings/keys, add the public key twice: as an **Authentication Key** and as a **Signing Key**.

### KeePassXC sync

The KeePassXC databases live in `~/KeePassXC`, and the same files are in `KeePassXC/current` on Google Drive, where another computer opens them through Google Drive for desktop. `kdbx-sync` keeps the two in step both ways with `rclone bisync`: a database saved on the other computer comes down, one saved here goes up. Only `*.kdbx` files take part, so a key file kept in the folder stays local. Google never sees inside the database: it's encrypted before it leaves the machine.

Nothing is lost when a sync replaces a copy: Drive's copy moves to `KeePassXC/history`, this machine's to `~/.local/state/kdbx-sync/replaced`, each with a timestamp. If both sides changed since the last sync, the newer copy keeps the name and the other stays beside it as `Passwords.conflict1.kdbx` (on both sides), with a desktop notification. Open the database, use **Database → Merge from database** on that file, save, then delete the conflict file. KeePassXC reloads an open database by itself when a sync replaces it (unless it has unsaved changes; then it offers to merge).

`kdbx-sync.path` runs it whenever a file in the folder is saved, `kdbx-sync.timer` every 5 minutes to pick up the other computer's saves. Both stay idle until the folder and rclone's config exist, and the script does nothing until its first `--resync`. It refuses to run if either side has no database at all, or if rclone's remote still has the `drive.file` scope.

Set up once per install:

1. **Make your own Google OAuth client** (once per Google account, not per install). rclone's built-in client is shared by every rclone user and often hits Google's sign-in limit ("rclone has reached its sign-in rate limit"). In [Google Cloud Console](https://console.cloud.google.com/): create a project, enable the Google Drive API, set up the OAuth consent screen as External with yourself as a test user, then create an OAuth client of type **Desktop app**. Publish the consent screen to Production: in test mode Google expires the sign-in after 7 days. Google hasn't verified this private client, so the sign-in shows an "unverified app" warning; choose Advanced and continue.
2. **Connect rclone to Google Drive** with scope `drive`. The narrower `drive.file` only shows rclone the files it created itself, so a database saved through Google Drive for desktop would be invisible to it. Run `rclone config`, choose `n` (new remote), name it `gdrive`, storage `drive`, paste the client ID and secret, choose scope `drive`, and accept the defaults for the rest. A browser window opens to sign in to Google and approve. Answering the prompts keeps the client secret out of shell history, which a `client_secret=…` argument wouldn't. To change an existing remote's scope: `rclone config update gdrive scope=drive`, then `rclone config reconnect gdrive:`.

   rclone keeps the client and its token in `~/.config/rclone/rclone.conf` (mode 600). The token can read the whole Drive, so it isn't in the repo and must never be.
3. Create the folder: `mkdir ~/KeePassXC`. Either save a new database there from KeePassXC, or let the first sync bring down the one already on Drive.
4. Start the triggers (`./install.sh` already enables them) and run the first sync, which copies what's missing each way. Where both sides have a file, the newer one wins and this machine's copy is kept in `replaced`:
   ```bash
   systemctl --user enable --now kdbx-sync.path kdbx-sync.timer
   kdbx-sync --resync
   ```

Check it with `journalctl --user -u kdbx-sync.service` and `rclone lsl gdrive:KeePassXC`; `kdbx-sync --dry-run` shows what the next sync would do. If a sync stops with an error that asks for `--resync`, run `kdbx-sync --resync`. To restore an older version, copy it from `gdrive:KeePassXC/history` (or `replaced`) over the database while KeePassXC has it closed.
