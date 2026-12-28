#!/usr/bin/env bash
set -euo pipefail

echo "=== Installing Vyom OS v2.0 (Obsidian Glass & Amber) ==="

# 1. Restore executable permissions (GitHub web upload strips +x)
chmod +x /usr/bin/vyom-apply-ui /usr/bin/vyom-marg /usr/bin/vyom-updater /usr/libexec/vyom-upgrade-helper

# 2. Install clean UI fonts, minimalist icon theme, kdialog (GUI updater), and Plymouth script plugin
dnf5 install -y rsms-inter-fonts papirus-icon-theme plymouth-plugin-script kdialog ||     dnf install -y rsms-inter-fonts papirus-icon-theme plymouth-plugin-script kdialog || true

# 3. Install Klassy for native crisp Redmond (Windows 11) minimize/maximize/close buttons
if command -v dnf5 >/dev/null 2>&1; then
    (dnf5 copr enable -y errornointernet/klassy && dnf5 install -y klassy) ||         echo "Warning: Klassy COPR unavailable for this Fedora release; falling back to default decoration."
else
    (dnf copr enable -y errornointernet/klassy && dnf install -y klassy) ||         echo "Warning: Klassy COPR unavailable for this Fedora release; falling back to default decoration."
fi

# 4. Activate Vyom OS Pure-Black Metallic V & Trishul Plymouth Boot/Reboot Splash
plymouth-set-default-theme vyom || echo "Warning: could not set plymouth theme"

# Rebuild initramfs inside the bootc container image so the new boot logo takes effect immediately
KVER="$(ls -1 /usr/lib/modules | head -n 1 || true)"
if [[ -n "$KVER" ]]; then
    echo "Rebuilding initramfs for kernel $KVER with Vyom Plymouth theme..."
    dracut --no-hostonly --kver "$KVER" --reproducible -v --add ostree -f "/usr/lib/modules/$KVER/initramfs.img" || true
fi

# 5. Clean DNF caches to keep container image lightweight
dnf5 clean all 2>/dev/null || dnf clean all 2>/dev/null || true

echo "=== Vyom OS v2.0 build complete ==="
