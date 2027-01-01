#!/usr/bin/env bash
set -oue pipefail

echo "=== Vyom OS 3.1 (Obsidian Master: Interactive Multi-Popup HUD, Full-Width Taskbar + Peek at Desktop & Phase 3) Build Setup ==="

rm -rf /usr/share/vyom-cosmic \
       /usr/bin/vyom-atmos* \
       /usr/bin/vyom-atmosphere* \
       /usr/bin/vyom-cosmic* \
       /usr/bin/vyom-world-switch \
       /etc/xdg/autostart/*atmos*.desktop \
       /etc/xdg/autostart/*atmosphere*.desktop \
       /etc/xdg/autostart/*cosmic*.desktop

find /usr/share/plasma/desktoptheme/VyomObsidian -name "*.svgz" -delete 2>/dev/null || true

for svg in \
  /usr/share/plasma/desktoptheme/VyomObsidian/widgets/panel-background.svg \
  /usr/share/plasma/desktoptheme/VyomObsidian/opaque/widgets/panel-background.svg \
  /usr/share/plasma/desktoptheme/VyomObsidian/solid/widgets/panel-background.svg \
  /usr/share/plasma/desktoptheme/VyomObsidian/dialogs/background.svg \
  /usr/share/plasma/desktoptheme/VyomObsidian/opaque/dialogs/background.svg \
  /usr/share/plasma/desktoptheme/VyomObsidian/solid/dialogs/background.svg; do
  if [ ! -f "$svg" ] || ! grep -q 'id="hint-stretch-borders"' "$svg"; then
    echo "ERROR: Invalid or missing 9-slice SVG: $svg" >&2
    exit 1
  fi
done

for asvg in decoration.svg close.svg maximize.svg restore.svg minimize.svg; do
  if [ ! -f "/usr/share/aurorae/themes/VyomObsidian/$asvg" ]; then
    echo "ERROR: Missing Aurorae window decoration asset: $asvg" >&2
    exit 1
  fi
done

# 2b. Fan out single-source Vyom glossy icons, Desktop icons & skel GTK defaults cleanly at build time
mkdir -p /usr/share/icons/Vyom-Obsidian/scalable/status \
         /usr/share/icons/hicolor/scalable/apps \
         /usr/share/plasma/plasmoids/org.vyom.controlcenter/contents/icons \
         /usr/share/plasma/plasmoids/org.vyom.omnisearch/contents/icons \
         /usr/share/plasma/plasmoids/org.vyom.hud/contents/icons \
         /etc/skel/Desktop \
         /etc/skel/.config/gtk-3.0 \
         /etc/skel/.config/gtk-4.0

for svgicon in /usr/share/icons/Vyom-Obsidian/scalable/apps/vyom-*.svg; do
  [ -f "$svgicon" ] || continue
  cp -f "$svgicon" /usr/share/icons/Vyom-Obsidian/scalable/status/
  cp -f "$svgicon" /usr/share/icons/hicolor/scalable/apps/
  cp -f "$svgicon" /usr/share/plasma/plasmoids/org.vyom.controlcenter/contents/icons/
  cp -f "$svgicon" /usr/share/plasma/plasmoids/org.vyom.omnisearch/contents/icons/
  cp -f "$svgicon" /usr/share/plasma/plasmoids/org.vyom.hud/contents/icons/
done

if [ -d /usr/share/vyom/desktop-icons ]; then
  cp -f /usr/share/vyom/desktop-icons/*.desktop /etc/skel/Desktop/
fi
if [ -d /usr/share/vyom/gtk-defaults/gtk-3.0 ]; then
  cp -f /usr/share/vyom/gtk-defaults/gtk-3.0/* /etc/skel/.config/gtk-3.0/
fi
if [ -d /usr/share/vyom/gtk-defaults/gtk-4.0 ]; then
  cp -f /usr/share/vyom/gtk-defaults/gtk-4.0/* /etc/skel/.config/gtk-4.0/
fi

# Verify every required bundled plasmoid icon landed cleanly
for req_icon in \
  /usr/share/plasma/plasmoids/org.vyom.controlcenter/contents/icons/vyom-control.svg \
  /usr/share/plasma/plasmoids/org.vyom.controlcenter/contents/icons/vyom-notify.svg \
  /usr/share/plasma/plasmoids/org.vyom.omnisearch/contents/icons/vyom-search.svg \
  /usr/share/plasma/plasmoids/org.vyom.hud/contents/icons/vyom-calendar.svg; do
  if [ ! -f "$req_icon" ]; then
    echo "ERROR: Missing fanned-out icon: $req_icon" >&2
    exit 1
  fi
done

for bin in /usr/bin/vyom-* /etc/greenboot/check/required.d/*.sh /etc/greenboot/green.d/*.sh /etc/greenboot/red.d/*.sh; do
  if [ -f "$bin" ]; then
    sed -i 's/\r$//' "$bin"
    chmod 0755 "$bin"
  fi
done

for dfile in /etc/skel/Desktop/*.desktop /usr/share/vyom/desktop-icons/*.desktop /usr/share/applications/vyom-*.desktop; do
  if [ -f "$dfile" ]; then
    sed -i 's/\r$//' "$dfile"
    chmod 0755 "$dfile"
  fi
done

for cfg in /usr/lib/systemd/user/vyom-*.service /usr/lib/systemd/user/vyom-*.timer /etc/profile.d/vyom-prompt.sh; do
  if [ -f "$cfg" ]; then
    sed -i 's/\r$//' "$cfg"
    chmod 0644 "$cfg"
  fi
done

for s in /usr/bin/vyom-* /etc/greenboot/check/required.d/*.sh; do
  if [ -f "$s" ] && head -n 1 "$s" | grep -q "bash"; then
    bash -n "$s"
  fi
done

if [ -x /usr/bin/vyom-clean-wallpaper ]; then
  for wp in /usr/share/wallpapers/VyomObsidian/contents/images/*.png \
            /usr/share/wallpapers/VyomObsidian/contents/images/*.jpg; do
    [ -f "$wp" ] && /usr/bin/vyom-clean-wallpaper "$wp" || true
  done
fi

dnf5 -y install jetbrains-mono-fonts playerctl 2>/dev/null || true
dnf5 -y install plasma-setup plasma-login-manager 2>/dev/null || true
dnf5 -y install greenboot 2>/dev/null || true
dnf5 -y install clamav clamav-update 2>/dev/null || true
dnf5 -y install zram-generator-defaults 2>/dev/null || true

if command -v gtk-update-icon-cache >/dev/null 2>&1; then
  gtk-update-icon-cache -f -t /usr/share/icons/Vyom-Obsidian 2>/dev/null || true
  gtk-update-icon-cache -f -t /usr/share/icons/hicolor 2>/dev/null || true
fi
if command -v update-desktop-database >/dev/null 2>&1; then
  update-desktop-database /usr/share/applications 2>/dev/null || true
fi

mkdir -p /var/lib/flatpak/overrides
cat <<'EOF' > /var/lib/flatpak/overrides/global
[Context]
filesystems=xdg-config/gtk-3.0:ro;xdg-config/gtk-4.0:ro;~/.themes:ro;~/.icons:ro;/usr/share/icons/Vyom-Obsidian:ro;

[Environment]
GTK_THEME=Breeze-Dark
XCURSOR_THEME=Vyom-Obsidian-Cursors
XCURSOR_SIZE=24
EOF

OS_RELEASE="/usr/lib/os-release"
if [ -f "$OS_RELEASE" ]; then
  sed -i \
    -e 's/^NAME=.*/NAME="Vyom OS"/' \
    -e 's/^PRETTY_NAME=.*/PRETTY_NAME="Vyom OS 3.1 (Obsidian Master)"/' \
    -e 's/^DEFAULT_HOSTNAME=.*/DEFAULT_HOSTNAME="vyom-os"/' \
    -e 's|^HOME_URL=.*|HOME_URL="https://github.com/shiv1008/vyom-os"|' \
    "$OS_RELEASE"

  grep -q '^VARIANT=' "$OS_RELEASE" \
    && sed -i 's/^VARIANT=.*/VARIANT="Vyom OS"/' "$OS_RELEASE" \
    || echo 'VARIANT="Vyom OS"' >> "$OS_RELEASE"
  grep -q '^VARIANT_ID=' "$OS_RELEASE" \
    && sed -i 's/^VARIANT_ID=.*/VARIANT_ID=vyom/' "$OS_RELEASE" \
    || echo 'VARIANT_ID=vyom' >> "$OS_RELEASE"
  grep -q '^IMAGE_ID=' "$OS_RELEASE" \
    && sed -i 's/^IMAGE_ID=.*/IMAGE_ID="vyom-os"/' "$OS_RELEASE" \
    || echo 'IMAGE_ID="vyom-os"' >> "$OS_RELEASE"
  grep -q '^IMAGE_VERSION=' "$OS_RELEASE" \
    && sed -i 's/^IMAGE_VERSION=.*/IMAGE_VERSION="3.1"/' "$OS_RELEASE" \
    || echo 'IMAGE_VERSION="3.1"' >> "$OS_RELEASE"
fi

cat <<'EOF' > /etc/vyom-release
VYOM_VERSION="3.1"
VYOM_CODENAME="Obsidian Master"
EOF

mkdir -p /etc/xdg
cat <<'EOF' > /etc/xdg/kcm-about-distrorc
[General]
LogoPath=/usr/share/icons/Vyom-Obsidian/scalable/apps/vyom-start.svg
Website=https://github.com/shiv1008/vyom-os
Variant=Obsidian Master Edition
UseOSReleaseVersion=false
Version=3.1
EOF

for svc in greenboot-healthcheck.service greenboot-set-rollback-trigger.service plasma-setup.service; do
  if systemctl list-unit-files "$svc" 2>/dev/null | grep -q "$svc"; then
    systemctl enable "$svc" 2>/dev/null || true
  fi
done

if ! command -v uupd >/dev/null 2>&1; then
  (dnf5 -y copr enable ublue-os/packages && dnf5 -y install uupd && dnf5 -y copr disable ublue-os/packages) || true
fi

systemctl disable rpm-ostreed-automatic.timer 2>/dev/null || true
systemctl disable flatpak-system-update.timer 2>/dev/null || true

if command -v uupd >/dev/null 2>&1 && systemctl list-unit-files uupd.timer 2>/dev/null | grep -q 'uupd.timer'; then
  systemctl disable bootc-fetch-apply-updates.timer 2>/dev/null || true
  systemctl enable uupd.timer
else
  mkdir -p /etc/systemd/system/bootc-fetch-apply-updates.service.d
  cat <<'EOF' > /etc/systemd/system/bootc-fetch-apply-updates.service.d/stage-only.conf
[Service]
ExecStart=
ExecStart=/usr/bin/bootc upgrade --quiet
EOF
  systemctl enable bootc-fetch-apply-updates.timer
fi

systemctl --global enable vyom-migrate.service
systemctl --global enable vyom-sentinel.timer

echo "if command -v plymouth-set-default-theme >/dev/null 2>&1 && [ -f /usr/share/plymouth/themes/vyom-obsidian/vyom-obsidian.plymouth ]; then
  plymouth-set-default-theme vyom-obsidian || true
fi
echo "=== Vyom OS 3.1 Build Setup Complete ===""
