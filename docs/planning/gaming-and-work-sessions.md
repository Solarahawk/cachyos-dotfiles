# Gaming and work sessions

Status: superseded for gaming by [plasma-gaming-mvp.md](plasma-gaming-mvp.md), written after reinstalling with KDE Plasma. The work-mode notes still apply. Written 2026-12-21.

## Goal

One install with two modes, chosen at sign-in:

1. **Gaming:** HDR and the best gaming experience available.
2. **Work:** general use and personal software projects, with a personalized manual-tiling window manager (Hyprland, Sway or Mango).

## Current state

- **Login:** greetd with the Noctalia greeter (`/usr/bin/noctalia-greeter-session`).
- **Sessions:** `/usr/share/wayland-sessions/` holds `hyprland.desktop` and `hyprland-uwsm.desktop`.
- **Gaming:** `gamescope` 3.17 and `steam` are installed.
- **Not installed:** KDE Plasma, Sway, any gamescope session package.

Each window manager or desktop adds its own `.desktop` file to `/usr/share/wayland-sessions/` when installed, and the greeter lists it as a choice. Several can be installed side by side.

To check: the Noctalia greeter shows a session picker.

## X11 or Wayland

**HDR requires Wayland.** Xorg has no HDR output path and none is being built, so i3 and any other X11 window manager are out for the gaming mode.

| | X11 (i3) | Wayland (Sway, Hyprland, Plasma) |
|---|---|---|
| HDR | None | Through Proton's Wayland driver or gamescope |
| Most games | Native | Run through XWayland; costs very little |
| Tearing and latency | Tears by default with no compositor; lowest latency | Synced by default; `allow_tearing` (Sway) or Hyprland's tearing option gets close to X11 |
| Adaptive sync | Fragile with several monitors | Set per output, reliable |
| Scaling | No per-monitor or proper fractional scaling | Per output, fractional |
| NVIDIA | Mature | Fine on driver 555 and later (explicit sync) |
| Future | Xorg is in maintenance mode | Where drivers and desktops are headed |

HDR quality differs between Wayland compositors. Best to roughest: gamescope's own session and KDE Plasma, then Hyprland, then Sway, whose support is marked experimental.

How games get HDR on Wayland:

- **Proton:** run the game through Wine's Wayland driver, e.g. launch options `PROTON_ENABLE_WAYLAND=1 PROTON_ENABLE_HDR=1 %command%`. Variable names change between Proton and Proton-GE versions, so check the release notes.
- **gamescope:** `gamescope --hdr-enabled -f -- %command%`. Nested gamescope needs an HDR-capable host compositor.

Laptop caveat: many built-in screens labelled HDR are HDR400 panels with no local dimming, where HDR can look worse than SDR. An external HDR monitor is where it pays off.

## Work mode

| Option | Source | Notes |
|---|---|---|
| Hyprland | pacman, already configured | Current setup; has HDR if ever needed |
| Sway | pacman | Closest to i3: same config syntax and container tree |
| Mango | not in Arch or CachyOS repos | Would need a source build, which works against reproducing the install; no HDR |
| Plasma + tiling script | pacman + KDE Store | Polonium (closest to i3, maintenance uncertain), Krohnkite (dynamic, maintained), Karousel (scrolling), or KWin's built-in zone tiling. None matches i3's container tree. Store scripts bypass pacman, so they'd be copied into the repo |

## Gaming mode

### Option 1: gamescope session (recommended)

- Package: `gamescope-session-cachyos` from the CachyOS repo (pacman). Adds a Steam Big Picture session, like SteamOS.
- gamescope drives the screen itself with HDR and adaptive sync; no desktop runs behind it.
- Steam only: other launchers' games are added to Steam as non-Steam games.
- Depends on `jupiter-hw-support` (Steam Deck support), harmless on a laptop.
- Touches none of the Hyprland, Noctalia or zsh config.

### Option 2: KDE Plasma session

- Package: `plasma-desktop` or `plasma-meta` (pacman).
- The most polished desktop HDR on Linux; Heroic, Lutris and Bottles work normally.
- Shares `~/.config` with the work session: Plasma writes `kdeglobals`, GTK and Qt theme settings, its own portal config and uses KWallet. Avoiding clashes needs per-desktop portal config (`hyprland-portals.conf`) and environment variables set per session instead of in `.zshenv`.

### Option 3: no separate session

- Launch games inside gamescope from Hyprland with HDR turned on for the monitor.
- Lightest, no logout. HDR quality depends on Hyprland, and it isn't a separate mode.

## Recommendation

Keep Hyprland (or move to Sway) for work, and add `gamescope-session-cachyos` as the gaming session. It gives the best HDR gaming and keeps the two modes fully separate. Choose Plasma instead only if a lot of gaming happens outside Steam.

## Next steps

1. Confirm the Noctalia greeter shows a session picker.
2. On a branch, install `gamescope-session-cachyos` and add it to `packages.txt`.
3. Sign in to the new session and test HDR, adaptive sync and a few games.
4. Update the README if the setup steps change.
5. Optional: try Sway alongside Hyprland (`sway` from pacman) before deciding the work-mode window manager.

Versions and flags here were current to the best of knowledge at writing; check release notes for Sway, Proton and gamescope before acting.
