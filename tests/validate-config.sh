#!/usr/bin/env bash
set -Eeuo pipefail
cd "$(dirname "$0")/.."

required_files=(
  "app/dnyaos-birthday"
  "app/dnyaos-media-center"
  "launchers/dnyaos-media-center.desktop"
  "theme/plank-launchers/media-controls.dockitem"
  "app/dnyaos-birthday-autostart.desktop"
  "app/dnyaos-birthday-preview.desktop"
  "app/dnyaos-dock-autostart.desktop"
  "app/dnyaos-effects-autostart.desktop"
  "app/dnyaos-widgets-autostart.desktop"
  "launchers/File-Manager.desktop"
  "launchers/Terminal.desktop"
  "launchers/Web-Browser.desktop"
  "launchers/whatsapp-web.desktop"
  "launchers/snapchat-web.desktop"
  "launchers/youtube-web.desktop"
  "theme/picom.conf"
  "theme/dnyaos-widgets.conf"
  "theme/wallpaper.svg"
  "theme/ladybug.svg"
  "theme/xfce4-desktop.xml"
  "theme/xfce4-panel.xml"
  "theme/xfwm4.xml"
  "theme/xsettings.xml"
)
for file in "${required_files[@]}"; do
  test -s "$file" || { echo "Missing or empty required file: $file" >&2; exit 1; }
done

grep -Fq -- '--security true' build-dnyaos.sh || { echo "Debian security updates are not enabled in live-build." >&2; exit 1; }
grep -Fq 'config/includes.chroot/etc/skel/.config/plank/dock1/launchers' build-dnyaos.sh || { echo "Plank launchers are not installed into the live user's profile." >&2; exit 1; }
grep -Fq 'theme/plank-launchers/*.dockitem' build-dnyaos.sh || { echo "Plank dock item files are not copied by the build." >&2; exit 1; }
grep -Fq 'cp theme/xfce4-panel.xml' build-dnyaos.sh || { echo "Custom XFCE panel configuration is not installed." >&2; exit 1; }
grep -Fq 'dnyaos-birthday --autostart' app/dnyaos-birthday-autostart.desktop || { echo "Birthday autostart command is missing." >&2; exit 1; }
grep -Fq 'firefox-esr --new-window https://www.youtube.com/' launchers/youtube-web.desktop || { echo "YouTube launcher command is missing." >&2; exit 1; }
grep -Fq 'name="use_compositing" type="bool" value="false"' theme/xfwm4.xml || { echo "XFWM4 compositor must be disabled when Picom is used." >&2; exit 1; }
grep -Fq 'NoDisplay=true' app/dnyaos-birthday-preview.desktop || { echo "Birthday preview shortcut should remain hidden from the app menu." >&2; exit 1; }
grep -Fq 'cp app/dnyaos-media-center config/includes.chroot/usr/local/bin/dnyaos-media-center' build-dnyaos.sh || { echo "Interactive media controller is not installed." >&2; exit 1; }
grep -Fq 'chmod 0755 config/includes.chroot/usr/local/bin/dnyaos-media-center' build-dnyaos.sh || { echo "Interactive media controller is not executable." >&2; exit 1; }
grep -Fq 'python3-gi' package-lists/dnyaos.list.chroot || { echo "Python GTK bindings are missing." >&2; exit 1; }
grep -Fq 'gir1.2-gtk-3.0' package-lists/dnyaos.list.chroot || { echo "GTK3 introspection package is missing." >&2; exit 1; }
if grep -Fq 'dnyaos-security.list.chroot' build-dnyaos.sh; then
  echo "Do not add a second security source when live-build --security is enabled." >&2
  exit 1
fi

for item in firefox files whatsapp-web snapchat-web youtube-web vlc terminal media-controls; do
  test -s "theme/plank-launchers/$item.dockitem" || { echo "Missing Plank dock item: $item" >&2; exit 1; }
done

echo "DnyaOS configuration checks passed."
