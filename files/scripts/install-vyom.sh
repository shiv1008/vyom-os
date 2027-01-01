#!/usr/bin/env bash
set -oue pipefail

echo "=== Vyom OS v2.0 (Phase 2: Native UX, Control Center Hub & Visual Polish) Build Setup ==="

# 1. Hard-purge any legacy v1.0 / v1.1 overlay files
rm -rf /usr/share/vyom-cosmic \
       /usr/bin/vyom-atmos* \
       /usr/bin/vyom-atmosphere* \
       /usr/bin/vyom-cosmic* \
       /usr/bin/vyom-world-switch \
       /etc/xdg/autostart/*atmos*.desktop \
       /etc/xdg/autostart/*atmosphere*.desktop \
       /etc/xdg/autostart/*cosmic*.desktop

# 2. Ensure no legacy .svgz files shadow our verified VyomObsidian SVGs
find /usr/share/plasma/desktoptheme/VyomObsidian -name "*.svgz" -delete 2>/dev/null || true

# Build-time validation of 9-slice Plasma SVGs & Aurorae window buttons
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

# 3. Sanitize line endings & enforce executable permissions on all Vyom tools & desktop icons
for bin in /usr/bin/vyom-migrate /usr/bin/vyom-doctor /usr/bin/vyom-update \
           /usr/bin/vyom-setup /usr/bin/vyom-apply-layout /usr/bin/vyom-cc-helper \
           /usr/bin/vyom-cc-privileged /usr/bin/vyom-hud-stats /usr/bin/vyom-reset-desktop \
           /usr/bin/vyom-clean-wallpaper; do
  if [ -f "$bin" ]; then
    sed -i 's/\r$//' "$bin"
    chmod 0755 "$bin"
  fi
done

for dfile in /etc/skel/Desktop/*.desktop /usr/share/vyom/desktop-icons/*.desktop; do
  if [ -f "$dfile" ]; then
    sed -i 's/\r$//' "$dfile"
    chmod 0755 "$dfile"
  fi
done

for cfg in /usr/lib/systemd/user/vyom-migrate.service /etc/profile.d/vyom-prompt.sh; do
  if [ -f "$cfg" ]; then
    sed -i 's/\r$//' "$cfg"
    chmod 0644 "$cfg"
  fi
done

# Fail the image build, not the desktop, if any Bash script has a syntax error
for s in /usr/bin/vyom-*; do
  if [ -f "$s" ] && head -n 1 "$s" | grep -q "bash"; then
    bash -n "$s"
  fi
done

# 4. Surgically remove bottom-right watermark from 4K Vyom Obsidian Horizon wallpaper
if [ -x /usr/bin/vyom-clean-wallpaper ]; then
  for wp in /usr/share/wallpapers/VyomObsidian/contents/images/*.png \
            /usr/share/wallpapers/VyomObsidian/contents/images/*.jpg; do
    [ -f "$wp" ] && /usr/bin/vyom-clean-wallpaper "$wp" || true
  done
fi

# 5. Optional crisp monospace font, playerctl, and Plasma Setup onboarding (non-fatal)
dnf5 -y install jetbrains-mono-fonts playerctl 2>/dev/null || true
dnf5 -y install plasma-setup plasma-login-manager 2>/dev/null || true

# 6. Rebuild icon theme caches cleanly (so new glossy vyom-control.svg loads immediately)
if command -v gtk-update-icon-cache >/dev/null 2>&1; then
  gtk-update-icon-cache -f -t /usr/share/icons/Vyom-Obsidian 2>/dev/null || true
  gtk-update-icon-cache -f -t /usr/share/icons/hicolor 2>/dev/null || true
fi

# 7. System-wide Flatpak theme bridge
mkdir -p /var/lib/flatpak/overrides
cat <<'EOF' > /var/lib/flatpak/overrides/global
[Context]
filesystems=xdg-config/gtk-3.0:ro;xdg-config/gtk-4.0:ro;~/.themes:ro;~/.icons:ro;/usr/share/icons/Vyom-Obsidian:ro;

[Environment]
GTK_THEME=Breeze-Dark
XCURSOR_THEME=Vyom-Obsidian-Cursors
XCURSOR_SIZE=24
EOF

# 8. Official OS Branding (v2.0)
OS_RELEASE="/usr/lib/os-release"
if [ -f "$OS_RELEASE" ]; then
  sed -i \
    -e 's/^NAME=.*/NAME="Vyom OS"/' \
    -e 's/^PRETTY_NAME=.*/PRETTY_NAME="Vyom OS 2.0 (Obsidian Native)"/' \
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
    && sed -i 's/^IMAGE_VERSION=.*/IMAGE_VERSION="2.0"/' "$OS_RELEASE" \
    || echo 'IMAGE_VERSION="2.0"' >> "$OS_RELEASE"
fi

cat <<'EOF' > /etc/vyom-release
VYOM_VERSION="2.0"
VYOM_CODENAME="Obsidian Native"
EOF

mkdir -p /etc/xdg
cat <<'EOF' > /etc/xdg/kcm-about-distrorc
[General]
LogoPath=/usr/share/icons/Vyom-Obsidian/scalable/apps/vyom-start.svg
Website=https://github.com/shiv1008/vyom-os
Variant=Obsidian & Gold Native Edition
UseOSReleaseVersion=false
Version=2.0
EOF

# 9. Enable Power Profiles & Plasma Setup (first-boot wizard only triggers on fresh installs with 0 users)
systemctl enable power-profiles-daemon.service 2>/dev/null || true
if systemctl list-unit-files plasma-setup.service 2>/dev/null | grep -q 'plasma-setup.service'; then
  systemctl enable plasma-setup.service 2>/dev/null || true
fi

# 10. Unified Background Automatic Updates (uupd primary, stage-only bootc fallback)
if ! command -v uupd >/dev/null 2>&1; then
  (dnf5 -y copr enable ublue-os/packages && dnf5 -y install uupd && dnf5 -y copr disable ublue-os/packages) || true
fi

systemctl disable rpm-ostreed-automatic.timer 2>/dev/null || true
systemctl disable flatpak-system-update.timer 2>/dev/null || true

if command -v uupd >/dev/null 2>&1 && systemctl list-unit-files uupd.timer 2>/dev/null | grep -q 'uupd.timer'; then
  systemctl disable bootc-fetch-apply-updates.timer 2>/dev/null || true
  systemctl enable uupd.timer
  echo "Configured automatic updates via uupd.timer"
else
  mkdir -p /etc/systemd/system/bootc-fetch-apply-updates.service.d
  cat <<'EOF' > /etc/systemd/system/bootc-fetch-apply-updates.service.d/stage-only.conf
[Service]
ExecStart=
ExecStart=/usr/bin/bootc upgrade --quiet
EOF
  systemctl enable bootc-fetch-apply-updates.timer
  echo "Configured stage-only automatic updates via bootc-fetch-apply-updates.timer"
fi

# 11. Enable automatic one-time per-version desktop & VFX migration for all logins
systemctl --global enable vyom-migrate.service

echo "=== Vyom OS v2.0 Build Setup Complete ==="
