#!/usr/bin/env bash
set -Eeuo pipefail
cd "$(dirname "$0")"

if [[ $EUID -ne 0 ]]; then
  echo "Please run with sudo: sudo bash ./build-dnyaos.sh"
  exit 1
fi
if [[ ! -f /etc/debian_version ]]; then
  echo "This build script must run in Debian or a Debian-based Linux environment."
  exit 1
fi

echo "Installing live-build and required tools..."
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y live-build debootstrap squashfs-tools xorriso git ca-certificates isolinux syslinux-common

LIVE_BUILD_KERNEL_HELPER=/usr/lib/live/build/lb_chroot_linux-image
LIVE_BUILD_KERNEL_HELPER_BACKUP=""
restore_live_build_helper() {
  if [[ -n "$LIVE_BUILD_KERNEL_HELPER_BACKUP" && -f "$LIVE_BUILD_KERNEL_HELPER_BACKUP" ]]; then
    cp -a "$LIVE_BUILD_KERNEL_HELPER_BACKUP" "$LIVE_BUILD_KERNEL_HELPER"
    rm -f "$LIVE_BUILD_KERNEL_HELPER_BACKUP"
  fi
}
if [[ -f "$LIVE_BUILD_KERNEL_HELPER" ]]; then
  LIVE_BUILD_KERNEL_HELPER_BACKUP=$(mktemp)
  cp -a "$LIVE_BUILD_KERNEL_HELPER" "$LIVE_BUILD_KERNEL_HELPER_BACKUP"
  trap restore_live_build_helper EXIT
  sed -i \
    -e 's@/dists/\${LB_PARENT_DISTRIBUTION}/Contents-@/dists/\${LB_PARENT_DISTRIBUTION}/main/Contents-@g' \
    -e 's@/dists/\${LB_DISTRIBUTION}/Contents-@/dists/\${LB_DISTRIBUTION}/main/Contents-@g' \
    "$LIVE_BUILD_KERNEL_HELPER"
fi

echo "Preparing clean build configuration..."
mkdir -p out
if [[ -d config ]]; then
  lb clean --purge
fi

lb config \
  --mode debian \
  --distribution trixie \
  --initsystem systemd \
  --mirror-bootstrap https://deb.debian.org/debian \
  --mirror-chroot https://deb.debian.org/debian \
  --mirror-binary https://deb.debian.org/debian \
  --architectures amd64 \
  --binary-images iso-hybrid \
  --debian-installer false \
  --archive-areas "main contrib non-free-firmware" \
  --firmware-chroot true \
  --firmware-binary true \
  --security true \
  --apt-recommends true \
  --iso-application "DnyaOS Live" \
  --iso-publisher "DnyaOS Project" \
  --iso-volume "DNYAOS_LIVE"

mkdir -p config/bootloaders
for bootloader in isolinux syslinux_common syslinux; do
  rm -rf "config/bootloaders/$bootloader"
  cp -aL "/usr/share/live/build/bootloaders/$bootloader" "config/bootloaders/$bootloader"
done

mkdir -p config/package-lists config/includes.chroot/etc/skel/Desktop config/includes.chroot/etc/skel/.config/autostart config/includes.chroot/etc/skel/.config/plank/dock1/launchers config/includes.chroot/usr/local/bin \
  config/includes.chroot/usr/share/applications \
  config/includes.chroot/usr/share/backgrounds/dnyaos \
  config/includes.chroot/usr/share/pixmaps \
  config/includes.chroot/usr/share/themes/DnyaOS/gtk-3.0 \
  config/includes.chroot/etc/lightdm \
  config/includes.chroot/etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml \
  config/includes.chroot/etc/xdg

cp package-lists/dnyaos.list.chroot config/package-lists/dnyaos.list.chroot
cp app/dnyaos-birthday config/includes.chroot/usr/local/bin/dnyaos-birthday
chmod 0755 config/includes.chroot/usr/local/bin/dnyaos-birthday
cp app/dnyaos-media-center config/includes.chroot/usr/local/bin/dnyaos-media-center
chmod 0755 config/includes.chroot/usr/local/bin/dnyaos-media-center
cp app/dnyaos-birthday.desktop app/dnyaos-birthday-preview.desktop config/includes.chroot/usr/share/applications/
cp app/dnyaos-birthday.desktop config/includes.chroot/etc/skel/Desktop/
chmod 0755 config/includes.chroot/etc/skel/Desktop/*.desktop
cp app/dnyaos-birthday-autostart.desktop config/includes.chroot/etc/skel/.config/autostart/dnyaos-birthday.desktop
cp app/dnyaos-dock-autostart.desktop app/dnyaos-effects-autostart.desktop app/dnyaos-widgets-autostart.desktop config/includes.chroot/etc/skel/.config/autostart/
cp theme/plank-launchers/*.dockitem config/includes.chroot/etc/skel/.config/plank/dock1/launchers/
cp theme/picom.conf config/includes.chroot/etc/xdg/picom.conf
cp theme/dnyaos-widgets.conf config/includes.chroot/etc/xdg/dnyaos-widgets.conf
cp theme/index.theme config/includes.chroot/usr/share/themes/DnyaOS/index.theme
cp theme/gtk.css config/includes.chroot/usr/share/themes/DnyaOS/gtk-3.0/gtk.css
cp theme/wallpaper.svg config/includes.chroot/usr/share/backgrounds/dnyaos/wallpaper.svg
cp theme/ladybug.svg config/includes.chroot/usr/share/pixmaps/dnyaos.svg
cp theme/lightdm-gtk-greeter.conf config/includes.chroot/etc/lightdm/lightdm-gtk-greeter.conf
cp theme/xfce4-desktop.xml config/includes.chroot/etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-desktop.xml
cp theme/xfce4-panel.xml config/includes.chroot/etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-panel.xml
cp theme/xsettings.xml config/includes.chroot/etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml/xsettings.xml
cp theme/xfwm4.xml config/includes.chroot/etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml/xfwm4.xml
cp launchers/*.desktop config/includes.chroot/usr/share/applications/
cp launchers/*.desktop config/includes.chroot/etc/skel/Desktop/
chmod 0755 config/includes.chroot/etc/skel/Desktop/*.desktop

rm -f out/DnyaOS-live-amd64.iso out/DnyaOS-live-amd64.iso.sha256
lb build
test -s live-image-amd64.hybrid.iso
mv -f live-image-amd64.hybrid.iso out/DnyaOS-live-amd64.iso
sha256sum out/DnyaOS-live-amd64.iso > out/DnyaOS-live-amd64.iso.sha256
echo "Build complete: out/DnyaOS-live-amd64.iso"
