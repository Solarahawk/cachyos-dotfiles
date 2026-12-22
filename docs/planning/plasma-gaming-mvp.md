# Plasma gaming MVP

Status: planned, not started. Written 2026-12-21. Supersedes the gaming-session recommendation in [gaming-and-work-sessions.md](gaming-and-work-sessions.md).

## Problem statement

How might I get sharp, smooth, HDR-correct gaming on a Radeon 680M laptop with a 3840×2400 OLED, starting with Steam, in a way that rebuilds from this repo and doesn't clash with a later Sway session?

## Hardware and what it implies

- **Acer Swift Edge 16 (SFA16-41):** Ryzen 7 6800U, Radeon 680M iGPU, 14 GiB usable RAM shared with the GPU.
- **Panel:** Samsung ATNA60YV05 OLED, 3840×2400, 60 Hz, no VRR. Its EDID lists PQ (SMPTE ST 2084) and BT.2020, about 617 nits peak and 0.005 nits black. It's a real HDR panel, not an HDR400 LCD.
- **The GPU, not HDR, is the limit.** Most games can't render at 3840×2400. 1920×1200 is exactly half each way, so it scales 2× with no blur.
- **No VRR at 60 Hz:** frame limits of 30 or 60 keep pacing even; adaptive sync isn't available.
- **Most of the library is older or lighter games, and most of those are SDR only.** For them, "HDR" means how SDR looks with HDR on: KWin's SDR mapping, or gamescope's inverse tone mapping (`--hdr-itm-enabled`).

## Recommended direction

Plasma is the gaming session; switching to the later Sway work session means logging out. HDR stays on in KWin all the time.

Every game starts through one repo-tracked wrapper, `~/.local/bin/game`. Steam launch options become `~/.local/bin/game %command%`, and Heroic will use the same wrapper later. It has two modes:

- **gamescope (default):** renders at 1920×1200 and scales 2× to the panel (`-w 1920 -h 1200 -W 3840 -H 2400 -S integer -f`), with `--hdr-enabled`, `--mangoapp`, an optional frame limit, and `gamemoderun`.
- **native (fallback):** `PROTON_ENABLE_WAYLAND=1`, KWin's own HDR, no gamescope. For games where nested gamescope breaks input.

proton-cachyos 11 has no `PROTON_ENABLE_HDR`. Its Wayland driver reads KWin's color-management info and turns DXVK HDR on by itself (`DXVK_NO_HDR` turns it off). That still needs a test.

`gamemode` switches the power profile to performance while a game runs. `scx_lavd` is the CPU scheduler. Gaming environment variables live only in the wrapper or in `~/.config/plasma-workspace/env/`, never in `.zshenv`, so Sway inherits none of them.

## Decisions

- **KWin's output config is tracked.** `~/.config/kwinoutputconfig.json` becomes a file link from `config/kwinoutputconfig.json`, so HDR, SDR brightness and scale come back after a reinstall.
- **scx_loader's config is a README step.** It lives in `/etc`, which stow can't link. The README gets the copy command; `install.sh` stays unchanged for now.
- **gamemode's config is a file link.** `config/gamemode.ini` links to `~/.config/gamemode.ini`, the first single-file link in `config/`. The README layout table gets a row for it and for `kwinoutputconfig.json`.

## Key assumptions to validate

- [ ] **KWin keeps the link when it saves.** KDE apps often save by writing a new file and renaming it over the old one, which replaces a link with a real file. Test: link the file, change a display setting, check `ls -l` still shows a link. If it doesn't, fall back to `install.sh` copying the file in and a manual `cp` back to the repo after changes.
- [ ] **Brightness churn is tolerable.** The same file stores screen brightness, so pressing the brightness keys will show it as modified in `git status`. Commit only deliberate changes.
- [ ] **KWin passes HDR to nested gamescope without `--hdr-debug-force-support`.** Test: an HDR game offers its HDR settings, and `--hdr-debug-heatmap` shows highlights above 400 nits.
- [ ] **proton-cachyos turns HDR on by itself on Wayland.** Test: native mode with an HDR game, check its in-game HDR toggle.
- [ ] **Nested gamescope is reliable with keyboard and mouse.** Test: mouse capture, Alt-Tab, the Shift-Tab overlay and controller input in 3–4 games.
- [ ] **SDR games look right with HDR on.** Compare KWin's SDR brightness with gamescope's inverse tone mapping on one older game. If both look worse than SDR mode, reconsider leaving HDR on all the time.
- [ ] **2× integer scaling beats KWin's smooth scaling at 1920×1200.** Compare side by side on one 3D game.
- [ ] **Steam scales correctly without `GDK_SCALE=2`** under Plasma at 2.25×.

## MVP scope

In:

1. Turn HDR on for eDP-1 and set SDR brightness; link `config/kwinoutputconfig.json` and run the link test above.
2. Remove `GDK_SCALE=2` from `home/.local/share/applications/steam.desktop`.
3. Write `home/.local/bin/game` with both modes. Add `.local/bin` to `KEEP_REAL` in `install.sh` so it stays a real folder.
4. Install `gamemode` and `lib32-gamemode` (add to `packages.txt`); add `config/gamemode.ini` with start and end scripts that call `powerprofilesctl`.
5. Configure `scx_loader` for `scx_lavd`; document the `/etc` copy step in the README.
6. Test 3–4 Steam games: one native-HDR game, one older SDR DX9 game, one controller game, one mouse-heavy game. Record which mode each needs in a table here.

Out: GOG and Epic, Sway, gamescope-session, switching HDR on and off automatically, TDP tuning.

## Not doing (and why)

- **gamescope-session as the gaming mode.** Its strengths (VRR, TVs, a couch interface, several displays) don't apply to a 60 Hz laptop screen played with keyboard and mouse. At most a one-evening comparison after the MVP.
- **Turning HDR on only while a game runs.** Extra moving parts for no clear gain, unless the SDR test fails.
- **Steam launch options in the repo.** Steam owns them. The wrapper is the part the repo can rebuild, and each launch option is one line pointing at it.
- **GOG and Epic now.** Heroic's "Add to Steam" plus the same wrapper makes them a small step once Steam works.
- **Global Proton environment variables.** The Wayland driver still breaks some launchers, so it's chosen per game.
- **Copying scx_loader's config from `install.sh`.** A README step is enough until a second reinstall shows it's worth automating.

## Open questions

- Which 3–4 games make the test set?
- Does the wrapper need a per-game override file (for example a frame limit or render size), or are its two modes plus command-line flags enough?

## Test results

| Game | API / HDR | Mode that works | Notes |
|---|---|---|---|
| | | | |
