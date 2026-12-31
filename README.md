# DnyaOS

DnyaOS is a Debian Live customization with XFCE, a dark blue/cyan theme, red accents, ladybug branding, a custom top panel, a Plank dock, transparent status widgets and a date-aware birthday greeting.

**This repository contains the build source, not a prebuilt ISO.** A real ISO is produced only after the GitHub Actions build succeeds.

## Build the ISO on GitHub
1. Open the **Actions** tab.
2. Select **Build DnyaOS ISO**.
3. Click **Run workflow** and run it on the `main` branch.
4. When the run finishes successfully, open the run and download the `DnyaOS-live-amd64` artifact. It contains the ISO and its SHA-256 checksum.
5. Test the ISO in a virtual machine before writing it to a USB.

The workflow builds a Debian 13 (Trixie) amd64 live image with XFCE. Live-build manages the Debian security repository through its `--security` option; the build does not add a second copy of that repository. It does not write to or format any USB or internal disk.

## Desktop experience
- XFCE with the DnyaOS dark theme, custom ladybug branding and original vector wallpaper.
- A custom dark top panel with the DnyaOS application menu, open-window list, system tray, date/time and session actions.
- A pre-populated Plank dock with Firefox, Files, WhatsApp Web, Snapchat Web, YouTube, VLC and Terminal.
- Picom provides window shadows and supported transparency effects. XFWM4 compositing is disabled so two compositors do not compete.
- Conky status panel with clock, uptime, CPU/RAM/disk usage, top processes and Playerctl media metadata.
- VLC and Playerctl for local media playback and metadata where supported.
- A dedicated DnyaOS Media Controls dock/app launcher with previous, play/pause and next controls for MPRIS-compatible players. It is a controller, not a replacement for a music streaming service.
- Firefox ESR shortcuts for WhatsApp Web, Snapchat Web and YouTube. These are web shortcuts, not standalone native apps; each opens in Firefox ESR. This keeps the image smaller and avoids brittle third-party wrappers. Browser services still require internet access and may change their own compatibility.

The concept artwork is a design target; exact widget placement and visual effects depend on the desktop session, display resolution and hardware. A successful ISO build and boot-metadata check do not replace a real live-boot test on the target PC.

## Birthday app
- The greeting is configured to appear automatically on 26 October when the XFCE session starts.
- **DnyaOS Birthday Edition** is available from the desktop and application menu.
- The manual preview shortcut is intentionally hidden from the desktop and application menu. To preview it on another date, run `dnyaos-birthday --preview` in a terminal.
- The automatic greeting is date-locked to 26 October.

## Local build
On Debian 13 or a compatible Debian-family system with internet access and at least 25–35 GB free space:
```bash
sudo bash ./build-dnyaos.sh
```
The output is placed in `out/`.
