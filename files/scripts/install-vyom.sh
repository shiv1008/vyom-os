#!/usr/bin/env bash
set -oue pipefail

echo "=== Vyom OS v1.2 Native Foundation Setup ==="

# 1. Hard-purge any legacy v1.0 / v1.1 overlay files from the image
rm -rf /usr/share/vyom-cosmic        /usr/bin/vyom-atmos*        /usr/bin/vyom-atmosphere*        /usr/bin/vyom-cosmic*        /usr/bin/vyom-world-switch        /etc/xdg/autostart/*atmos*.desktop        /etc/xdg/autostart/*atmosphere*.desktop        /etc/xdg/autostart/*cosmic*.desktop

# 2. Sanitize line endings (in case edited on Windows) and set permissions
for bin in /usr/bin/vyom-migrate /usr/bin/vyom-doctor /usr/bin/vyom-update /usr/bin/vyom-setup; do
  if [ -f "$bin" ]; then
    sed -i 's/\r$//' "$bin"
    chmod 0755 "$bin"
  fi
done

for svc in /usr/lib/systemd/user/vyom-migrate.service; do
  if [ -f "$svc" ]; then
    sed -i 's/\r$//' "$svc"
    chmod 0644 "$svc"
  fi
done

# 3. Official OS Branding (keeps Fedora VERSION_ID intact for DNF/Flatpak compatibility)
OS_RELEASE="/usr/lib/os-release"
if [ -f "$OS_RELEASE" ]; then
  sed -i     -e 's/^NAME=.*/NAME="Vyom OS"/'     -e 's/^PRETTY_NAME=.*/PRETTY_NAME="Vyom OS 1.2 (Native)"/'     -e 's/^DEFAULT_HOSTNAME=.*/DEFAULT_HOSTNAME="vyom-os"/'     -e 's|^HOME_URL=.*|HOME_URL="https://github.com/shiv1008/vyom-os"|'     "$OS_RELEASE"

  grep -q '^VARIANT=' "$OS_RELEASE"     && sed -i 's/^VARIANT=.*/VARIANT="Vyom OS"/' "$OS_RELEASE"     || echo 'VARIANT="Vyom OS"' >> "$OS_RELEASE"

  grep -q '^VARIANT_ID=' "$OS_RELEASE"     && sed -i 's/^VARIANT_ID=.*/VARIANT_ID=vyom/' "$OS_RELEASE"     || echo 'VARIANT_ID=vyom' >> "$OS_RELEASE"

  grep -q '^IMAGE_ID=' "$OS_RELEASE"     && sed -i 's/^IMAGE_ID=.*/IMAGE_ID="vyom-os"/' "$OS_RELEASE"     || echo 'IMAGE_ID="vyom-os"' >> "$OS_RELEASE"

  grep -q '^IMAGE_VERSION=' "$OS_RELEASE"     && sed -i 's/^IMAGE_VERSION=.*/IMAGE_VERSION="1.2"/' "$OS_RELEASE"     || echo 'IMAGE_VERSION="1.2"' >> "$OS_RELEASE"
fi

cat <<'EOF' > /etc/vyom-release
VYOM_VERSION="1.2"
VYOM_CODENAME="Native"
EOF

# KDE System Settings -> About This System branding
mkdir -p /etc/xdg
cat <<'EOF' > /etc/xdg/kcm-about-distrorc
[General]
LogoPath=/usr/share/icons/Papirus-Dark/64x64/places/start-here-kde.svg
Website=https://github.com/shiv1008/vyom-os
Variant=Native Foundation (Linux + Windows + Android)
UseOSReleaseVersion=false
Version=1.2
EOF

# 4. Configure unified background auto-updates (uupd primary, stage-only bootc fallback)
if ! command -v uupd >/dev/null 2>&1; then
  (dnf5 -y copr enable ublue-os/packages && dnf5 -y install uupd && dnf5 -y copr disable ublue-os/packages) || true
fi

# Prevent lock conflicts between competing update timers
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

# 5. Enable automatic one-time per-version user desktop migration for all logins
systemctl --global enable vyom-migrate.service

echo "=== Vyom OS v1.2 Build Setup Complete ==="
