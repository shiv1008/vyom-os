#!/usr/bin/env bash
set -oue pipefail

VYOM_VERSION="$(cat /usr/share/vyom/VERSION 2>/dev/null || echo '4.4')"
VYOM_CODENAME="Obsidian"

echo "=== Vyom OS ${VYOM_VERSION} (${VYOM_CODENAME}) Build Setup ==="

# 0. Materialize glossy Vyom icons, .desktop launchers, MIME handlers & soundscape
python3 /usr/share/vyom/vyom-build-assets.py /
python3 /usr/share/vyom/vyom-build-sounds.py /

# 1. Remove legacy overlay & obsolete pre-4.4 custom widget leftovers
rm -rf /usr/share/vyom-cosmic \
       /usr/bin/vyom-atmos* \
       /usr/bin/vyom-atmosphere* \
       /usr/bin/vyom-cosmic* \
       /usr/bin/vyom-world-switch \
       /usr/bin/vyom-clean-wallpaper \
       /usr/bin/vyom-hud-stats \
       /usr/bin/vyom-omni-helper \
       /usr/bin/vyom-cc-helper \
       /usr/bin/vyom-cc-privileged \
       /usr/bin/vyom-browser /usr/bin/vyom-play /usr/bin/vyom-vision /usr/bin/vyom-notes \
       /usr/share/applications/vyom-browser.desktop /usr/share/applications/vyom-play.desktop \
       /usr/share/applications/vyom-vision.desktop /usr/share/applications/vyom-notes.desktop \
       /usr/share/plasma/plasmoids/org.vyom.hud \
       /usr/share/plasma/plasmoids/org.vyom.omnisearch \
       /usr/share/plasma/plasmoids/org.vyom.controlcenter \
       /etc/xdg/autostart/*atmos*.desktop \
       /etc/xdg/autostart/*atmosphere*.desktop \
       /etc/xdg/autostart/*cosmic*.desktop

# 1b. Remove non-essential PIM/legacy bloat while keeping Brave, Kate, Gwenview, Okular, Ark, Spectacle, KCalc, Dolphin, Konsole & Discover
BLOAT_CANDIDATES=(
  firefox firefox-langpacks
  kwrite
  elisa-player haruna dragon
  plasma-welcome khelpcenter kdebugsettings kfind kcharselect
  skanpage krfb krdc neochat
  kontact kmail akregator kaddressbook korganizer
)
TO_REMOVE=()
for pkg in "${BLOAT_CANDIDATES[@]}"; do
  if rpm -q "$pkg" >/dev/null 2>&1; then
    TO_REMOVE+=("$pkg")
  fi
done
if [ "${#TO_REMOVE[@]}" -gt 0 ]; then
  echo "Trimming non-essential base packages: ${TO_REMOVE[*]}"
  dnf5 -y remove --setopt=clean_requirements_on_remove=False "${TO_REMOVE[@]}"
fi

# 2. Fan out single-source 9-slice SVGs (zero seams, zero .svgz)
THEME_DIR="/usr/share/plasma/desktoptheme/VyomObsidian"
find "$THEME_DIR" -name "*.svgz" -delete 2>/dev/null || true
mkdir -p "$THEME_DIR/opaque/widgets" "$THEME_DIR/solid/widgets" "$THEME_DIR/translucent/widgets" \
         "$THEME_DIR/opaque/dialogs" "$THEME_DIR/solid/dialogs" "$THEME_DIR/translucent/dialogs"

cp -f "$THEME_DIR/widgets/panel-background.svg" "$THEME_DIR/opaque/widgets/panel-background.svg"
cp -f "$THEME_DIR/widgets/panel-background.svg" "$THEME_DIR/solid/widgets/panel-background.svg"
cp -f "$THEME_DIR/widgets/panel-background.svg" "$THEME_DIR/translucent/widgets/panel-background.svg"
cp -f "$THEME_DIR/dialogs/background.svg"       "$THEME_DIR/opaque/dialogs/background.svg"
cp -f "$THEME_DIR/dialogs/background.svg"       "$THEME_DIR/solid/dialogs/background.svg"
cp -f "$THEME_DIR/dialogs/background.svg"       "$THEME_DIR/translucent/dialogs/background.svg"
cp -f "$THEME_DIR/dialogs/background.svg"       "$THEME_DIR/widgets/background.svg"

for svg in \
  "$THEME_DIR/widgets/panel-background.svg" \
  "$THEME_DIR/opaque/widgets/panel-background.svg" \
  "$THEME_DIR/solid/widgets/panel-background.svg" \
  "$THEME_DIR/dialogs/background.svg"; do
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

# 3. Fan out glossy Vyom icons, desktop shortcuts & skel GTK defaults
mkdir -p /usr/share/icons/Vyom-Obsidian/scalable/status \
         /usr/share/icons/Vyom-Obsidian/scalable/places \
         /usr/share/icons/hicolor/scalable/apps \
         /etc/skel/Desktop \
         /etc/skel/.config/gtk-3.0 \
         /etc/skel/.config/gtk-4.0

for svgicon in /usr/share/icons/Vyom-Obsidian/scalable/apps/vyom-*.svg; do
  [ -f "$svgicon" ] || continue
  cp -f "$svgicon" /usr/share/icons/Vyom-Obsidian/scalable/status/
  cp -f "$svgicon" /usr/share/icons/hicolor/scalable/apps/
done

if [ -f /usr/share/icons/Vyom-Obsidian/scalable/apps/vyom-peek.svg ]; then
  cp -f /usr/share/icons/Vyom-Obsidian/scalable/apps/vyom-peek.svg /usr/share/icons/Vyom-Obsidian/scalable/places/user-desktop.svg
  cp -f /usr/share/icons/Vyom-Obsidian/scalable/apps/vyom-peek.svg /usr/share/icons/Vyom-Obsidian/scalable/apps/user-desktop.svg
  cp -f /usr/share/icons/Vyom-Obsidian/scalable/apps/vyom-peek.svg /usr/share/icons/Vyom-Obsidian/scalable/places/desktop.svg
fi

if [ -d /usr/share/vyom/desktop-icons ]; then
  cp -f /usr/share/vyom/desktop-icons/*.desktop /etc/skel/Desktop/
fi

# 3b. Materialize GTK4 mirror, Plasma theme colors & greenboot status hooks
mkdir -p /usr/share/vyom/gtk-defaults/gtk-4.0 /etc/greenboot/green.d /etc/greenboot/red.d
cp -f /usr/share/vyom/gtk-defaults/gtk-3.0/gtk.css      /usr/share/vyom/gtk-defaults/gtk-4.0/gtk.css
cp -f /usr/share/vyom/gtk-defaults/gtk-3.0/settings.ini /usr/share/vyom/gtk-defaults/gtk-4.0/settings.ini
cp -f /usr/share/color-schemes/VyomObsidianGold.colors  /usr/share/plasma/desktoptheme/VyomObsidian/colors

cat <<'EOF' > /etc/greenboot/green.d/10-vyom-green-stamp.sh
#!/usr/bin/env bash
mkdir -p /var/lib/vyom-sentinel
date -Iseconds > /var/lib/vyom-sentinel/last-green-boot
EOF

cat <<'EOF' > /etc/greenboot/red.d/10-vyom-red-log.sh
#!/usr/bin/env bash
mkdir -p /var/lib/vyom-sentinel
echo "$(date -Iseconds) RED BOOT DETECTED — preparing automatic rollback if retries exhaust" >> /var/lib/vyom-sentinel/sentinel.log
EOF

cp -f /usr/share/vyom/gtk-defaults/gtk-3.0/* /etc/skel/.config/gtk-3.0/
cp -f /usr/share/vyom/gtk-defaults/gtk-4.0/* /etc/skel/.config/gtk-4.0/

# 4. Sanitize CRLF, enforce permissions & syntax-check all Bash and Python scripts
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
  if [ -f "$s" ]; then
    first_line="$(head -n 1 "$s")"
    if echo "$first_line" | grep -q "bash"; then
      bash -n "$s"
    elif echo "$first_line" | grep -q "python3"; then
      python3 -m py_compile "$s"
    fi
  fi
done

# 5. Verify genuine 3840x2160 4K wallpaper is present (no runtime watermark-erasing hacks)
WP_PATH="/usr/share/wallpapers/VyomObsidian/contents/images/3840x2160.png"
if [ ! -f "$WP_PATH" ]; then
  echo "ERROR: Missing 4K wallpaper at $WP_PATH" >&2
  exit 1
fi
python3 - "$WP_PATH" <<'PYEOF'
import sys
from PIL import Image
im = Image.open(sys.argv[1])
if im.size != (3840, 2160):
    raise SystemExit(f"ERROR: Wallpaper dimensions are {im.size}, expected (3840, 2160)")
print(f"Verified genuine 4K wallpaper: {im.size}")
PYEOF

# 6. Optional plasma-setup / login manager (only truly optional components remain non-fatal)
dnf5 -y install plasma-setup plasma-login-manager || echo "Notice: plasma-setup/plasma-login-manager not installed from base repos"

# 7. Activate Plymouth 3D Diamond-V + LUKS Splash
if [ -f /usr/share/plymouth/themes/vyom-obsidian/vyom-obsidian.plymouth ]; then
  echo "Activating Plymouth theme: vyom-obsidian (ShowDelay=0)..."
  mkdir -p /etc/plymouth
  cat <<'EOF' > /etc/plymouth/plymouthd.conf
[Daemon]
Theme=vyom-obsidian
ShowDelay=0
DeviceTimeout=8
EOF
  if command -v plymouth-set-default-theme >/dev/null 2>&1; then
    plymouth-set-default-theme vyom-obsidian
  fi
  ln -sfn /usr/share/plymouth/themes/vyom-obsidian/vyom-obsidian.plymouth \
          /usr/share/plymouth/themes/default.plymouth
else
  echo "ERROR: Missing vyom-obsidian.plymouth theme!" >&2
  exit 1
fi

# 8. Rebuild icon & desktop MIME databases
if command -v gtk-update-icon-cache >/dev/null 2>&1; then
  gtk-update-icon-cache -f -t /usr/share/icons/Vyom-Obsidian || true
  gtk-update-icon-cache -f -t /usr/share/icons/hicolor || true
fi
if command -v update-desktop-database >/dev/null 2>&1; then
  update-desktop-database /usr/share/applications || true
fi

# 9. System-wide Flatpak theme bridge (read-only theme assets only)
mkdir -p /var/lib/flatpak/overrides
cat <<'EOF' > /var/lib/flatpak/overrides/global
[Context]
filesystems=xdg-config/gtk-3.0:ro;xdg-config/gtk-4.0:ro;~/.themes:ro;~/.icons:ro;/usr/share/icons/Vyom-Obsidian:ro;

[Environment]
GTK_THEME=Breeze-Dark
XCURSOR_THEME=Vyom-Obsidian-Cursors
XCURSOR_SIZE=24
EOF

# 10. Official OS Branding (derived from authoritative /usr/share/vyom/VERSION)
OS_RELEASE="/usr/lib/os-release"
if [ -f "$OS_RELEASE" ]; then
  sed -i \
    -e 's/^NAME=.*/NAME="Vyom OS"/' \
    -e "s/^PRETTY_NAME=.*/PRETTY_NAME=\"Vyom OS ${VYOM_VERSION} (${VYOM_CODENAME})\"/" \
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
    && sed -i "s/^IMAGE_VERSION=.*/IMAGE_VERSION=\"${VYOM_VERSION}\"/" "$OS_RELEASE" \
    || echo "IMAGE_VERSION=\"${VYOM_VERSION}\"" >> "$OS_RELEASE"
fi

cat <<EOF > /etc/vyom-release
VYOM_VERSION="${VYOM_VERSION}"
VYOM_CODENAME="${VYOM_CODENAME}"
EOF

mkdir -p /etc/xdg
cat <<EOF > /etc/xdg/kcm-about-distrorc
[General]
LogoPath=/usr/share/icons/Vyom-Obsidian/scalable/apps/vyom-start.svg
Website=https://github.com/shiv1008/vyom-os
Variant=${VYOM_CODENAME} Edition
UseOSReleaseVersion=false
Version=${VYOM_VERSION}
EOF

# 11. Enable greenboot, plasma-setup, automatic updates (fixed uupd + Flatpak fallback!) & user units
for svc in greenboot-healthcheck.service greenboot-set-rollback-trigger.service plasma-setup.service; do
  if systemctl list-unit-files "$svc" 2>/dev/null | grep -q "$svc"; then
    systemctl enable "$svc"
  fi
done

if ! command -v uupd >/dev/null 2>&1; then
  (dnf5 -y copr enable ublue-os/packages && dnf5 -y install uupd && dnf5 -y copr disable ublue-os/packages) || echo "Notice: uupd unavailable; falling back to bootc + flatpak timers."
fi

systemctl disable rpm-ostreed-automatic.timer 2>/dev/null || true

if command -v uupd >/dev/null 2>&1 && systemctl list-unit-files uupd.timer 2>/dev/null | grep -q 'uupd.timer'; then
  # uupd handles BOTH atomic OS and Flatpak updates cleanly
  systemctl disable bootc-fetch-apply-updates.timer 2>/dev/null || true
  systemctl disable flatpak-system-update.timer 2>/dev/null || true
  systemctl enable uupd.timer
else
  # Fallback preserves BOTH stage-only OS updates AND independent Flatpak auto-updates
  mkdir -p /etc/systemd/system/bootc-fetch-apply-updates.service.d
  cat <<'EOF' > /etc/systemd/system/bootc-fetch-apply-updates.service.d/stage-only.conf
[Service]
ExecStart=
ExecStart=/usr/bin/bootc upgrade --quiet
EOF
  systemctl enable bootc-fetch-apply-updates.timer
  if systemctl list-unit-files flatpak-system-update.timer 2>/dev/null | grep -q 'flatpak-system-update.timer'; then
    systemctl enable flatpak-system-update.timer
  fi
fi

systemctl --global enable vyom-migrate.service
systemctl --global enable vyom-sentinel.timer
systemctl --global enable vyom-sound.service

echo "=== Vyom OS ${VYOM_VERSION} Build Setup Complete ==="
