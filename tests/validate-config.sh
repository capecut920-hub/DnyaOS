#!/usr/bin/env bash
set -Eeuo pipefail
cd "$(dirname "$0")/.."

required_files=(
  "app/dnyaos-birthday"
  "app/dnyaos-birthday-autostart.desktop"
  "app/dnyaos-birthday-preview.desktop"
  "app/dnyaos-dock-autostart.desktop"
  "app/dnyaos-effects-autostart.desktop"
  "app/dnyaos-widgets-autostart.desktop"
  "launchers/File-Manager.desktop"
  "launchers/Web-Browser.desktop"
  "launchers/whatsapp-web.desktop"
  "launchers/snapchat-web.desktop"
  "launchers/youtube-web.desktop"
  "theme/picom.conf"
  "theme/dnyaos-widgets.conf"
  "theme/wallpaper.svg"
  "theme/ladybug.svg"
  "theme/xfce4-desktop.xml"
  "theme/xsettings.xml"
)
for file in "${required_files[@]}"; do
  test -s "$file" || { echo "Missing or empty required file: $file" >&2; exit 1; }
done

grep -Fq -- '--security true' build-dnyaos.sh || { echo "Debian security updates are not enabled in live-build." >&2; exit 1; }
grep -Fq 'config/includes.chroot/etc/skel/.config/plank/dock1/launchers' build-dnyaos.sh || { echo "Plank launchers are not installed into the live user's profile." >&2; exit 1; }
grep -Fq 'theme/plank-launchers/*.dockitem' build-dnyaos.sh || { echo "Plank dock item files are not copied by the build." >&2; exit 1; }
grep -Fq 'dnyaos-birthday --autostart' app/dnyaos-birthday-autostart.desktop || { echo "Birthday autostart command is missing." >&2; exit 1; }
grep -Fq 'firefox-esr --new-window https://www.youtube.com/' launchers/youtube-web.desktop || { echo "YouTube launcher command is missing." >&2; exit 1; }

for item in firefox files whatsapp-web snapchat-web youtube-web vlc; do
  test -s "theme/plank-launchers/$item.dockitem" || { echo "Missing Plank dock item: $item" >&2; exit 1; }
done

echo "DnyaOS configuration checks passed."
