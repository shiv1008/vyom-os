#!/usr/bin/env bash
set -oue pipefail

echo "=== Vyom OS v1.5 (Phase 1: Obsidian & Gold Visual Core) Build Setup ==="

# 1. Hard-purge any legacy v1.0 / v1.1 overlay files
rm -rf /usr/share/vyom-cosmic \
       /usr/bin/vyom-atmos* \
       /usr/bin/vyom-atmosphere* \
       /usr/bin/vyom-cosmic* \
       /usr/bin/vyom-world-switch \
       /etc/xdg/autostart/*atmos*.desktop \
       /etc/xdg/autostart/*atmosphere*.desktop \
       /etc/xdg/autostart/*cosmic*.desktop

# 2. Ensure no legacy .svgz files shadow our verified v1.5 VyomObsidian SVGs
find /usr/share/plasma/desktoptheme/VyomObsidian -name "*.svgz" -delete 2>/dev/null || true

# Verify every 9-slice SVG has hint-stretch-borders at build time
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

# 3. Sanitize line endings & enforce executable permissions on all Vyom tools
for bin in /usr/bin/vyom-migrate /usr/bin/vyom-doctor /usr/bin/vyom-update \
           /usr/bin/vyom-setup /usr/bin/vyom-apply-layout /usr/bin/vyom-cc-helper \
           /usr/bin/vyom-hud-stats /usr/bin/vyom-reset-desktop; do
  if [ -f "$bin" ]; then
    sed -i 's/\r$//' "$bin"
    chmod 0755 "$bin"
  fi
done

for cfg in /usr/lib/systemd/user/vyom-migrate.service /etc/profile.d/vyom-prompt.sh; do
  if [ -f "$cfg" ]; then
    sed -i 's/\r$//' "$cfg"
    chmod 0644 "$cfg"
  fi
done

# Fail the image build, not the desktop, if any Vyom script has a syntax error
for s in /usr/bin/vyom-*; do
  [ -f "$s" ] && bash -n "$s"
done

# Optional crisp monospace font & playerctl for live media card (non-fatal)
dnf5 -y install jetbrains-mono-fonts playerctl 2>/dev/null || true

# 4. Rebuild icon theme cache cleanly
if command -v gtk-update-icon-cache >/dev/null 2>&1; then
  gtk-update-icon-cache -f -t /usr/share/icons/Vyom-Obsidian 2>/dev/null || true
fi

# 5. System-wide Flatpak theme bridge (so Flatpak apps inherit GTK3/GTK4 Obsidian CSS & icons)
mkdir -p /var/lib/flatpak/overrides
cat <<'EOF' > /var/lib/flatpak/overrides/global
[Context]
filesystems=xdg-config/gtk-3.0:ro;xdg-config/gtk-4.0:ro;~/.themes:ro;~/.icons:ro;/usr/share/icons/Vyom-Obsidian:ro;

[Environment]
GTK_THEME=Breeze-Dark
XCURSOR_THEME=Vyom-Obsidian-Cursors
XCURSOR_SIZE=24
EOF

# 6. Official OS Branding (preserves Fedora VERSION_ID for DNF/Flatpak compatibility)
OS_RELEASE="/usr/lib/os-release"
if [ -f "$OS_RELEASE" ]; then
  sed -i \
    -e 's/^NAME=.*/NAME="Vyom OS"/' \
    -e 's/^PRETTY_NAME=.*/PRETTY_NAME="Vyom OS 1.5 (Obsidian Visual Core)"/' \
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
    && sed -i 's/^IMAGE_VERSION=.*/IMAGE_VERSION="1.5"/' "$OS_RELEASE" \
    || echo 'IMAGE_VERSION="1.5"' >> "$OS_RELEASE"
fi

cat <<'EOF' > /etc/vyom-release
VYOM_VERSION="1.5"
VYOM_CODENAME="Obsidian Visual Core"
EOF

# KDE System Settings -> About This System branding
mkdir -p /etc/xdg
cat <<'EOF' > /etc/xdg/kcm-about-distrorc
[General]
LogoPath=/usr/share/icons/Vyom-Obsidian/scalable/apps/vyom-start.svg
Website=https://github.com/shiv1008/vyom-os
Variant=Obsidian & Gold Native Edition
UseOSReleaseVersion=false
Version=1.5
EOF

# 7. Unified Background Automatic Updates (uupd primary, stage-only bootc fallback)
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

# 8. Enable automatic one-time per-version desktop & VFX migration for all logins
systemctl --global enable vyom-migrate.service

echo "=== Vyom OS v1.5 Build Setup Complete ==="
