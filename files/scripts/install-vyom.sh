#!/usr/bin/env bash
set -oue pipefail
echo "=== Vyom OS 3.0 build ==="

# Remove parts of older versions, even if their files are still in the repository
rm -rf /usr/share/vyom-cosmic /usr/bin/vyom-atmos* /usr/bin/vyom-cosmic* /usr/bin/vyom-world-switch \
       /usr/share/plasma/plasmoids/org.vyom.* /usr/share/aurorae/themes/VyomObsidian \
       /usr/share/vyom/gtk-defaults /etc/greenboot/check/required.d/*vyom* \
       /etc/greenboot/green.d/*vyom* /etc/greenboot/red.d/*vyom* \
       /etc/systemd/system/greenboot-set-rollback-trigger.service.d/10-vyom-final.conf \
       /usr/lib/systemd/user/vyom-sentinel.* /usr/share/polkit-1/rules.d/49-vyom-controlcenter.rules \
       /usr/bin/vyom-{ai,cc-helper,cc-privileged,hud-stats,omni-helper,sandbox,shield}
for f in /etc/skel/.config/gtk-{3.0,4.0}/{gtk.css,settings.ini}; do
  if [ -f "$f" ] && grep -qi vyom "$f"; then rm -f "$f"; fi
done

test -f /usr/share/plasma/desktoptheme/VyomObsidian/widgets/panel-background.svg
test -f /usr/share/wallpapers/VyomObsidian/contents/images/3840x2160.png

for f in /usr/bin/vyom-* /usr/share/applications/vyom-*.desktop /usr/share/vyom/desktop-icons/*.desktop; do
  [ -f "$f" ] || continue
  sed -i 's/\r$//' "$f"
  chmod 0755 "$f"
done
# Fail the build, not the desktop, on a script syntax error
for f in /usr/bin/vyom-*; do
  if head -n1 "$f" | grep -q bash; then bash -n "$f"; fi
done

if [ -x /usr/bin/vyom-clean-wallpaper ]; then
  /usr/bin/vyom-clean-wallpaper /usr/share/wallpapers/VyomObsidian/contents/images/3840x2160.png || true
fi
dnf5 -y install jetbrains-mono-fonts || true
gtk-update-icon-cache -f -t /usr/share/icons/Vyom-Obsidian 2>/dev/null || true
update-desktop-database /usr/share/applications 2>/dev/null || true

OS_RELEASE=/usr/lib/os-release
set_os() { if grep -q "^$1=" "$OS_RELEASE"; then sed -i "s|^$1=.*|$1=$2|" "$OS_RELEASE"; else echo "$1=$2" >> "$OS_RELEASE"; fi; }
set_os NAME '"Vyom OS"'
set_os PRETTY_NAME '"Vyom OS 3.0"'
set_os DEFAULT_HOSTNAME '"vyom-os"'
set_os VARIANT '"Vyom OS"'
set_os VARIANT_ID vyom
set_os IMAGE_ID '"vyom-os"'
set_os IMAGE_VERSION '"3.0"'
printf 'VYOM_VERSION="3.0"\n' > /etc/vyom-release
mkdir -p /etc/xdg
cat > /etc/xdg/kcm-about-distrorc <<'CONF'
[General]
LogoPath=/usr/share/icons/Vyom-Obsidian/scalable/apps/vyom-start.svg
Website=https://github.com/shiv1008/vyom-os
Version=3.0
CONF

# Automatic updates
if ! command -v uupd >/dev/null 2>&1; then
  (dnf5 -y copr enable ublue-os/packages && dnf5 -y install uupd && dnf5 -y copr disable ublue-os/packages) || true
fi
systemctl disable rpm-ostreed-automatic.timer 2>/dev/null || true
systemctl disable flatpak-system-update.timer 2>/dev/null || true
if command -v uupd >/dev/null 2>&1 && systemctl list-unit-files uupd.timer | grep -q uupd.timer; then
  systemctl disable bootc-fetch-apply-updates.timer 2>/dev/null || true
  systemctl enable uupd.timer
else
  mkdir -p /etc/systemd/system/bootc-fetch-apply-updates.service.d
  printf '[Service]\nExecStart=\nExecStart=/usr/bin/bootc upgrade --quiet\n' \
    > /etc/systemd/system/bootc-fetch-apply-updates.service.d/stage-only.conf
  systemctl enable bootc-fetch-apply-updates.timer
fi

systemctl --global enable vyom-migrate.service
echo "=== Vyom OS 3.0 build complete ==="
