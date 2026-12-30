# DnyaOS

DnyaOS is a Debian Live customization with XFCE, a dark blue/cyan desktop theme, red accents, ladybug branding, a configured Plank dock, transparent status widgets, and a date-aware birthday greeting.

**This repository contains the build source, not a prebuilt ISO.** A real ISO is produced only after the GitHub Actions build succeeds.

## Build the ISO on GitHub
1. Open the **Actions** tab.
2. Select **Build DnyaOS ISO**.
3. Click **Run workflow** and run it on the `main` branch.
4. When the run finishes successfully, open the run and download the `DnyaOS-live-amd64` artifact. It contains the ISO and its SHA-256 checksum.
5. Test the ISO in a virtual machine before writing it to a USB.

The workflow builds a Debian 13 (Trixie) amd64 live image with XFCE. Debian security repositories are enabled. It does not write to or format any USB or internal disk.

## Desktop experience
- XFCE with a dark DnyaOS theme, custom ladybug branding and original vector wallpaper.
- A pre-populated Plank dock with Firefox, Files, WhatsApp Web, Snapchat Web, YouTube and VLC launchers.
- Picom compositor for window shadows and supported transparency effects.
- Conky status panel with clock, uptime, CPU/RAM/disk usage, top processes and Playerctl media metadata.
- VLC and Playerctl for local music playback and media-control integration where supported.
- Firefox ESR shortcuts for WhatsApp Web, Snapchat Web and YouTube. These are web shortcuts, not standalone native apps.

The concept artwork is a design target; exact widget placement and visual effects depend on the desktop session, display resolution and hardware. A successful ISO build and boot-metadata check do not replace a real live-boot test on the target PC.

## Birthday app
- The greeting is configured to appear automatically on 26 October when the XFCE session starts.
- Click **DnyaOS Birthday Edition** in the application menu or desktop to open the date-aware birthday app.
- Use `dnyaos-birthday --preview` or **Preview Birthday Screen** to preview it any day.
- The automatic greeting is date-locked to 26 October.

## Local build
On Debian 13 or a compatible Debian-family system with internet access and at least 25–35 GB free space:
```bash
sudo bash ./build-dnyaos.sh
```
The output is placed in `out/`.
