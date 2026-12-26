# Gaming on this laptop: what we learned

Written 2026-12-25, just before wiping the CachyOS install these notes come from. This is the summary to read first after a reinstall. The how-to for the launcher is in the [README](../README.md#gaming); the original plan and the full test log are in [plasma-gaming-mvp.md](planning/plasma-gaming-mvp.md).

**Desktop change, 2026-12-26:** these tests ran under KDE Plasma. The laptop now runs MangoWM, where nothing has been tested yet. The hardware findings still hold; the display commands below are updated for MangoWM, and anything that depended on Plasma is marked.

## Read this first

1. **The cooling is faulty. Fix it before playing anything demanding.** The laptop overheats and cuts its own power within a minute or two of starting a heavy game. This is hardware, so a new install won't change it. See [Overheating](#overheating).
2. **Run the panel at 1920×1200, scale 1, HDR off, while gaming.** At 3840×2400 the desktop alone nearly fills the GPU's 512 MiB of video memory, and games crash.
3. **Don't force GPU clocks to maximum.** Leave them on automatic.
4. **Expect light and older games only.** The Radeon 680M managed about 30 fps, with drops, in The Ascent at low settings. The cooling fault may have lowered that result; it wasn't checked at the time.

## Hardware

| | |
|---|---|
| Model | Acer Swift Edge 16, SFA16-41 (board `Globefish_RBU`, Acer platform name `HH6MR`) |
| CPU / GPU | Ryzen 7 6800U, Radeon 680M (Rembrandt), no discrete GPU |
| Memory | 14 GiB usable, shared with the GPU. 512 MiB is reserved as video memory, with no firmware setting to raise it; the GPU can borrow about 7.4 GiB more (GTT), which is where evicted buffers go |
| Panel | Samsung ATNA60YV05 OLED, 3840×2400, 60 Hz, no VRR. Real HDR: PQ and BT.2020, about 617 nits peak |
| Battery | 44.4 Wh of the original 53.9 Wh (82%) on 2026-12-22. Voltage sags about 1 V under a 40 W load |
| Firmware | Insyde V1.09 (2023-10-04). 1.11 is available but **not installed**; see [BIOS update](#bios-update-without-windows) |

Linux on this laptop:

- **No fan control or fan speed.** No fan sensor and no `platform_profile` are exposed, so the performance power profile only changes CPU behaviour, not cooling.
- **Working sensors:** `k10temp` (CPU), `amdgpu` (GPU temperature, chip power, clock), `acpitz` (board), `nvme`. hwmon numbers can change between boots, so look sensors up by name.
- **Harmless boot messages:** `ucsi_acpi … PPM init failed` (USB-C status isn't available) and an ACPI `AE_NOT_FOUND` error appear on every boot.

## Overheating

**Status: not fixed.** Warhammer 40,000: Inquisitor - Martyr powered the laptop off on every launch, on mains power with a full battery, even with `--fps 30`. Readings from `power-log` on 2026-12-22:

| Time | CPU | GPU | Chip power | What was happening |
|---|---|---|---|---|
| 20:15:28 | 55 °C | 46 °C | 4 W | Before launch |
| 20:15:39 | 95 °C | 68 °C | 28 W | Game starting, 11 seconds later |
| 20:15:52 | 84 °C | 85 °C | 40 W | GPU reaches 100% |
| 20:16:00 | 100 °C | 101 °C | 45 W | Climbing up to 3–4 °C a second |
| 20:16:09 | 117 °C | 121 °C | 52 W | Last reading before the power cut |

The next boot's kernel log confirmed it: `Previous system reset reason [0x00200a00]: internal CPU thermal limit was tripped`. The charger stayed connected and the battery stayed full, so they weren't the cause.

**Likely fault:** the fan can be heard, but little or no hot air comes out. Reaching 95 °C in 11 seconds at 20–30 W suggests heat isn't getting from the chip to the heatsink (dried thermal paste, loose heatsink or failed heat pipe), possibly with dust as well. Nobody has opened it to check.

**To fix it:** clean the vents and fins first. If that doesn't help, have the heatsink checked and the thermal paste replaced.

**To check the repair:** run `power-log` while something demanding runs. The chip should level off at about 95 °C or lower. If it keeps climbing past that, stop.

**Diagnosing a sudden power-off:**

- The journal simply stops, with no shutdown messages, and can miss the last 30 seconds or so. Files written just before the cut can be left empty.
- `journalctl -k | grep -i 'reset reason'` on the next boot is the best evidence, but not reliable: after the first crash it showed only the generic `0x00080800` that every normal reboot shows.
- `power-log` was what settled it, because it forces every reading to disk.
- One earlier abrupt end (2026-12-22, about 00:49, on battery) was different and is unexplained: the battery drained from about 65% to nearly empty by morning, so the laptop may have frozen while still on.

**Protection now in place:** `~/.local/bin/game` closes the game at 98 °C, and `config/gamemode.ini` no longer pins the GPU clock (it stayed at 2200 MHz even at 121 °C). The cutoff was tested with stand-in processes and a fake sensor, **not yet with a real game or real heat**.

## Display and video memory

Video memory used by the Plasma desktop, before a game starts (MangoWM's use hasn't been measured; it's likely lower, since there's no plasmashell):

| | 3840×2400 | 1920×1200, Steam GPU web views off |
|---|---|---|
| Total (not counting KWin) | ~480 MiB | 116 MiB |
| Steam's web views | 212 MiB | 0 |
| plasmashell | 136 MiB | 47 MiB |
| Xwayland | 93 MiB | 45 MiB |

- **How it fails:** the kernel logs `Not enough memory for command submission!`, the game drops to 2–10 fps, then Xwayland aborts and takes Steam and the game with it. KWin can also report `Atomic commit failed: No space left on device`.
- **HDR at 3840×2400 doesn't fit.** HDR at 1920×1200 is untested. Under MangoWM the desktop is SDR: its docs say HDR needs its `wl-only` branch and the Vulkan renderer.
- **Switch the panel for gaming,** then restart Steam, because running programs keep their 4K buffers:

  ```bash
  wlr-randr --output eDP-1 --mode 1920x1200@60Hz --scale 1
  ```

- **Switch back for desktop use** (the setting in `config/mango/dms/outputs.conf`, from DMS's Displays page):

  ```bash
  wlr-randr --output eDP-1 --mode 3840x2400@60Hz --scale 2
  ```

  Both commands pass `wlr-randr --dryrun`; neither has been used before a game yet. Under Plasma the desktop scale was 2.25, set with `kscreen-doctor`.
- **The launcher follows the switch.** `~/.local/bin/game` reads the panel's current mode with `wlr-randr --json` (the physical mode; `mmsg get monitor` reports the size after scaling) and gives gamescope that output size. Under Plasma it used `kscreen-doctor`; until it was changed, it always assumed 3840×2400 under MangoWM. If the lookup fails it still falls back to 3840×2400.
- **`config/kwinoutputconfig.json` holds Plasma's gaming state** (1920×1200, scale 1, HDR and wide color off). MangoWM ignores it.
- **Steam's setting:** Settings → Interface → turn off "Enable GPU accelerated rendering in web views", then restart Steam. It isn't in the repo.
- **System memory also runs short.** The Ascent pushed about 1.6 GB into swap. Rough RAM use: Steam 1.9 GB, a browser 1.5 GB, Claude desktop 1.2 GB, all of Plasma 1.1 GB. Closing apps helps as much as a lighter desktop would.

## Launching games

- **Per game in Steam:** Compatibility set to `proton-cachyos-slr`, launch options `~/.local/bin/game --fps 30 %command%`. Steam stores these, not the repo.
- **ananicy-cpp makes games slow.** CachyOS runs Steam at nice 16 with idle I/O, and games inherit it. The launcher resets it. On a distribution without ananicy-cpp this isn't needed.
- **gamemode needs you in the `gamemode` group,** or it logs `Not authorized`. `install.sh` adds you; log out and back in afterwards. Its "Refused to renice" messages are harmless.
- **Leave gamemode's CPU governor alone.** Switching it overrides power-profiles-daemon under amd-pstate.
- **`--fps 30` doesn't guarantee a light load.** The GPU still ran at 100% while Inquisitor loaded.
- **Borderless in `--native` mode renders at the desktop's full resolution,** which is unplayable at 3840×2400.
- **`-dx11` does nothing in The Ascent.** Choose DX11 in the game's own settings.
- **Never reuse `--hdr-debug-force-support`.** On the old Hyprland setup it made gamescope output SDR, so that setup most likely never showed real HDR.
- **proton-cachyos has no `PROTON_ENABLE_HDR`;** it reads HDR support from the compositor (KWin, under Plasma) by itself.

## Which session

| Session | Result |
|---|---|
| MangoWM (current install) | Not tested yet |
| **Plasma at 1920×1200** (previous install) | **Best so far.** Same frame rate as the Steam session, and Wi-Fi, brightness and sleep work |
| Gamescope session (`gamescope-session-cachyos`) | No faster. Steam's interface stayed at 3840×2400 and lagged, Wi-Fi was soft-blocked after three minutes and stayed off at the next login, and changing brightness triggered an amdgpu warning |
| Hyprland (previous install) | The Ascent ran, most likely because the desktop was SDR |

- That package also enables a service that points the login screen's autologin at the Steam session. `install.sh` masks it (`cachyos-gamescope-autologin.service`).
- If Wi-Fi is off after using that session, check `rfkill list`, then run `rfkill unblock wifi`.

## Games tested

| Game | Result |
|---|---|
| The Ascent (Steam) | Marked **does not pass**. Best case about 30 fps with hitches and drops to 15: 1920×1200 panel, SDR, Low/Medium, FSR Performance, DX11 set in-game, `--fps 30` |
| Warhammer 40,000: Inquisitor - Martyr (Steam) | **Overheats the laptop.** No fair result until the cooling is fixed |

## BIOS update without Windows

**Not done yet.** Installed: 1.09. [Acer's downloads](https://www.acer.com/us-en/support/product-support/SFA16-41/downloads) list 1.10 (2024-03, a LogoFAIL security fix) and 1.11 (2026-06, "System optimization"). Neither mentions heat. **Don't flash until the laptop stays on reliably:** losing power partway could stop it booting. The firmware's minimum version equals its current one, so assume you can't go back.

If Windows is ever installed on this laptop, Acer's own updater is the supported route. From Linux, following [ArchWiki](https://wiki.archlinux.org/title/Flashing_BIOS_from_Linux#Acer) (no report found of anyone doing it on this model):

1. Download `BIOS_Acer_1.11_A_A.zip`, then unpack it and the updater inside. Don't run the updater, and don't use Wine:

   ```bash
   7z x BIOS_Acer_1.11_A_A.zip && 7z x HH6MR111.exe -oextracted
   ```

2. Check the image. For 1.11, `sha256sum extracted/abobios.bin` gave `6ffde7329b4488df9ae7814ff3f966096177e0c29d6f6d4ccf7ac93bcb718e82`. It starts with `4d 5a` (an EFI program) and has no capsule header, which is normal: `fwupd` adds one. The laptop's firmware ID, `99dd86a1-e302-4c78-9935-e7900838bfb9`, is inside it next to version 1.11, and its signing certificate is one the firmware trusts. The signature itself wasn't verified.
3. Get the System Firmware device ID from `fwupdmgr get-devices`. It was `f660f6cc239770609f97359addb14ace30d49346`.
4. With the laptop cool, fully charged, plugged in, and a live USB ready:

   ```
   sudo fwupdtool install-blob extracted/abobios.bin DEVICE-ID
   ```

5. Reboot. Check that the flashing screen says HH6MR and 1.11, then don't touch it until it finishes.
6. If Linux doesn't start, check that Secure Boot is still off and put the boot loader first in the boot order.

`fwupdmgr update` won't find this update: Acer doesn't publish it to the Linux firmware service (LVFS).

## After a reinstall

1. Fix the cooling, and confirm it with `power-log`.
2. On CachyOS with Mango, follow the README's [First-time setup](../README.md#first-time-setup). It covers packages, links and the `gamemode` group.
3. Do the steps the repo can't: the scx_loader commands in the README's [Gaming](../README.md#gaming) section, Steam's web view setting, and each game's compatibility tool and launch options.
4. Test a light game first, with `power-log` running.

On another distribution, `home/.local/bin/game` and `power-log` still apply, but `install.sh`, `packages.txt`, `proton-cachyos-slr`, scx_loader and the ananicy-cpp notes are specific to CachyOS.

**Versions tested (under Plasma):** kernel 7.3.9-1-cachyos, Mesa 26.3.3, Plasma and KWin 6.8.4, gamescope 3.17.0, proton-cachyos-slr 11.0.20261204, gamemode 1.8.2, scx-scheds 1.1.5, MangoHud 0.8.4.

## Not finished

- Everything under MangoWM: a first light game, its video memory use at both panel modes, and Steam (XWayland) at scale 2.
- Switching the panel to 1920×1200 automatically when a game starts, with an option to stay at full resolution. Proposed, not built.
- HDR at 1920×1200, and `--native` mode with an HDR game.
- A fair test set of 3–4 lighter games, including controller and mouse-heavy ones.
- GOG and Epic through Heroic with the same launcher.
