# Plasma gaming MVP

Status: stopped on 2026-12-22, when the laptop turned out to overheat; the install was then wiped. **[laptop-gaming.md](../laptop-gaming.md) has the conclusions and is more current than this plan**, which first assumed HDR would stay on. Written 2026-12-21. Supersedes the gaming-session recommendation in [gaming-and-work-sessions.md](gaming-and-work-sessions.md).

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

The wrapper holds the performance power profile for the game's lifetime (`powerprofilesctl launch`), so power-profiles-daemon restores the previous profile on exit, even after a crash. gamemode raises priority but leaves the GPU clocks (see Findings) and CPU governor alone: with amd-pstate-epp, its governor switch would override power-profiles-daemon. `scx_lavd` is the CPU scheduler. Gaming environment variables live only in the wrapper or in `~/.config/plasma-workspace/env/`, never in `.zshenv`, so Sway inherits none of them.

## Decisions

- **KWin's output config is tracked.** `~/.config/kwinoutputconfig.json` becomes a file link from `config/kwinoutputconfig.json`, so HDR, SDR brightness and scale come back after a reinstall.
- **scx_loader's config is a README step.** It lives in `/etc`, which stow can't link. The README gets the copy command; `install.sh` stays unchanged for now.
- **gamemode's config is a file link.** `config/gamemode.ini` links to `~/.config/gamemode.ini`, one of the first single-file links in `config/`. The README layout table gets a row for it and for `kwinoutputconfig.json`.

## Key assumptions to validate

- [x] **KWin keeps the link when it saves.** Confirmed 2026-12-21: turning HDR on with `kscreen-doctor` wrote through the link. KDE apps often save by writing a new file and renaming it over the old one, which replaces a link with a real file. Test: link the file, change a display setting, check `ls -l` still shows a link. If it doesn't, fall back to `install.sh` copying the file in and a manual `cp` back to the repo after changes.
- [ ] **Brightness churn is tolerable.** The same file stores screen brightness, so pressing the brightness keys will show it as modified in `git status`. Commit only deliberate changes.
- [x] **KWin passes HDR to nested gamescope without `--hdr-debug-force-support`.** Confirmed with The Ascent: its swapchain switched to FP16 scRGB when HDR was turned on in-game. Test: an HDR game offers its HDR settings, and `--hdr-debug-heatmap` shows highlights above 400 nits.
- [ ] **proton-cachyos turns HDR on by itself on Wayland.** Test: native mode with an HDR game, check its in-game HDR toggle.
- [ ] **Nested gamescope is reliable with keyboard and mouse.** Test: mouse capture, Alt-Tab, the Shift-Tab overlay and controller input in 3–4 games.
- [ ] **SDR games look right with HDR on.** Compare KWin's SDR brightness with gamescope's inverse tone mapping on one older game. If both look worse than SDR mode, reconsider leaving HDR on all the time.
- [ ] **2× integer scaling beats KWin's smooth scaling at 1920×1200.** Compare side by side on one 3D game.
- [ ] **Steam scales correctly without `GDK_SCALE=2`** under Plasma at 2.25×.

## MVP scope

In:

1. [x] Turn HDR and wide color gamut on for eDP-1 and link `config/kwinoutputconfig.json`. SDR brightness is at KWin's default of 400 nits; tune it in System Settings.
2. [x] Drop the `GDK_SCALE=2` Steam launcher. Without it the file matched the system's `steam.desktop`, so the override was removed instead.
3. [x] Write `home/.local/bin/game` with both modes, plus `--fps`, `--size` and `--grab-cursor`. `.local/bin` is in `KEEP_REAL`.
4. [x] Install `gamemode` and `lib32-gamemode` (needs sudo; listed in `packages.txt`). `config/gamemode.ini` is linked.
5. [x] Write `/etc/scx_loader.toml` and enable `scx_loader` (needs sudo; the README has the commands).
6. [ ] Test 3–4 Steam games: one native-HDR game, one older SDR DX9 game, one controller game, one mouse-heavy game. Record which mode each needs in a table here.

Out: GOG and Epic, Sway, gamescope-session, switching HDR on and off automatically, TDP tuning.

## Not doing (and why)

- **gamescope-session as the gaming mode.** Its strengths (VRR, TVs, a couch interface, several displays) don't apply to a 60 Hz laptop screen played with keyboard and mouse. At most a one-evening comparison after the MVP.
- **Turning HDR on only while a game runs.** Extra moving parts for no clear gain, unless the SDR test fails.
- **Steam launch options in the repo.** Steam owns them. The wrapper is the part the repo can rebuild, and each launch option is one line pointing at it.
- **GOG and Epic now.** Heroic's "Add to Steam" plus the same wrapper makes them a small step once Steam works.
- **Global Proton environment variables.** The Wayland driver still breaks some launchers, so it's chosen per game.
- **Copying scx_loader's config from `install.sh`.** A README step is enough until a second reinstall shows it's worth automating.

## Findings

- **4K HDR doesn't fit in 512 MiB.** With KWin's HDR on, The Ascent crashed three times in three setups with `Not enough memory for command submission` and KWin failing to allocate display buffers. With HDR off it ran stably. The 680M's VRAM carve-out is 512 MiB; the firmware has no setting to raise it.
- **Hyprland never showed real HDR.** `--hdr-debug-force-support` makes gamescope output SDR when the host doesn't advertise HDR, and the desktop was SDR, so the old setup never carried 4K HDR buffers.
- **Steam's low priority leaks into games.** ananicy-cpp runs Steam as a `Launcher` (nice 16, idle I/O); games without their own rule inherit it. The wrapper now resets this.
- **The desktop fills the 512 MiB before a game starts.** Measured at idle on 2026-12-22, from per-process GPU usage (`/proc/*/fdinfo`): plasmashell 136 MiB, Steam's web views 212 MiB, Xwayland 93 MiB, Claude desktop 29 MiB; about 480 MiB in all, not counting KWin. The firmware has no setting to raise the carve-out. Every one of those buffers is sized for 3840×2400, so the game is left almost nothing, gets evicted to system memory (the 2 fps drops), and eventually a submission fails. HDR only makes the buffers bigger.
- **gamemode needs the `gamemode` group** to raise priority and change system settings; `install.sh` now adds it.
- **The laptop overheats and cuts its own power (2026-12-22).** Warhammer 40,000: Inquisitor - Martyr powered it off on every launch, even with `--fps 30`. `power-log` caught the CPU at 117 °C and the GPU at 121 °C about 40 seconds after launch, and the next boot reported `internal CPU thermal limit was tripped`. The cooling itself needs checking (fan, vents, thermal paste). gamemode's forced GPU clocks kept the chip at 2200 MHz throughout, so they're now off, and `game` closes the game at 98 °C.

- **The gamescope session (tested 2026-12-22) didn't beat Plasma at 1920×1200.** Steam offers no output resolution for the built-in panel, only a maximum game resolution, so its interface rendered at 3840×2400 and felt laggy. The Ascent played the same as under Plasma, so freeing memory no longer changes frame rates: the 680M itself is the limit. Laptop integration was rough: Wi-Fi connected, then was soft-blocked by rfkill three minutes in (still blocked at the next Plasma login), and Steam's brightness control triggered an amdgpu kernel warning (`power.c:81 map_index_from_stream`).

## Open questions

- Is HDR worth keeping at all on this laptop? Options: switch the panel to 1920×1200 with HDR while a game runs (a quarter of the buffer memory, but the panel's scaler is softer than integer scaling), HDR only for light games, or SDR everywhere.

- Which 3–4 games make the test set?
- Does the wrapper need a per-game override file (for example a frame limit or render size), or are its two modes plus command-line flags enough?

## Test results

Verdict: **Pass** (keep for laptop play), **Marginal** (playable with compromises) or **Does not pass**.

| Game | Store / API | Sessions tried | Best settings | Frame rate | Verdict | Notes |
|---|---|---|---|---|---|---|
| The Ascent (UE4) | Steam / DX12, DX11 | Plasma (gamescope wrapper, `--native`), gamescope session | Panel 1920×1200, SDR, Low/Medium, FSR Performance, DX11 (set in-game; the `-dx11` argument is ignored), `--fps 30` | ~30, frequent hitches and drops to 15 | **Does not pass** (2026-12-22) | HDR came on in nested gamescope without any force flag. Crashed after switching to exclusive Fullscreen at Epic-level settings: the kernel reported GPU memory exhaustion (`Not enough memory for command submission`), KWin's Xwayland aborted, and Steam (an X11 client) died with it, taking the game down. The 680M has only a 512 MiB VRAM carve-out. Retried at Borderless, Medium, FSR Performance: same failure about two minutes after HDR came on, and gamescope's `mangoapp` overlay aborted with Xwayland. So it isn't the game's settings; the suspect is 4K HDR buffers that KWin, gamescope and Xwayland keep in that 512 MiB. `--native` with HDR: Borderless locked the game to 3840×2400, so it barely ran; KWin itself then failed to allocate display buffers (`Atomic commit failed: No space left on device`, `Modeset failed`), and Xwayland aborted again. Under Hyprland the same game ran, but there the desktop was SDR and `--hdr-debug-force-support` makes gamescope output SDR, so real 4K HDR output was probably never in use. Desktop HDR off, gamescope mode, SDR: **stable**, no GPU memory errors (the game offers no HDR, as expected with KWin in SDR). Still laggy, with two fixable causes: the game inherited Steam's nice 16 and idle I/O (ananicy-cpp has no rule for The Ascent), and gamemode wasn't allowed to change GPU clocks (user not in the `gamemode` group). Both fixed. Retest (Low, `--fps 30`): drops to 10 and 2 fps, then the same Xwayland abort (`The CS has been rejected (-12)`). Unplayable on this setup. Panel at 1920×1200 (scale 1), Steam's GPU web views off, Steam restarted: desktop VRAM fell from ~480 to 116 MiB; a 5-minute session ended with no GPU errors or crashes, and gamemode's GPU clocks applied. Smoother: high 20s to 30 fps, with frequent drops to 15 or lower. The `-dx11` launch argument had no effect, but switching to DX11 in the game's own settings did: a steady ~30 fps with occasional hitches. **Playable: gamescope, SDR, panel at 1920×1200, Low/Medium, FSR Performance, DX11 (in-game), `--fps 30`** |
