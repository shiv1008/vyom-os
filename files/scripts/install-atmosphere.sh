#!/usr/bin/env bash
# Vyom OS v5.0 (Living Atmosphere) — Container Finalizer & CI Gate
set -euo pipefail

echo "=================================================================="
echo "  VYOM OS v5.0.1-atmosphere — Finalizing Image & Running CI Gate"
echo "=================================================================="

# Ensure executable flags survive GitHub zip/web uploads
chmod 755 \
  /usr/bin/vyom-atmos-ctl \
  /usr/bin/vyom-atmos-system \
  /usr/bin/vyom-atmos-media \
  /usr/bin/vyom-atmos-blob \
  /usr/bin/vyom-atmos-clock \
  /usr/bin/vyom-atmos-sandbox \
  /usr/bin/vyom-atmos-updater \
  /usr/bin/vyom-atmos-power \
  /usr/bin/vyom-atmos-selftest \
  /usr/libexec/vyom-atmosphere-firstboot

# Optional Fedora packages for full Dolphin/Settings glass (kvantum) + XWayland GPU blur hint (xprop).
# Guarded with `|| true` so a repo hiccup never fails the core atomic OS build.
if command -v dnf >/dev/null 2>&1; then
  dnf install -y --setopt=install_weak_deps=False kvantum xprop 2>/dev/null || \
  dnf install -y --setopt=install_weak_deps=False kvantum xorg-x11-utils 2>/dev/null || \
  echo "[WARN] Optional kvantum/xprop not installed; continuing with native Aurorae/Plasma blur + backdrop refraction."
fi

# Register Plymouth teardrop theme (initramfs module bakes it right after this script)
if command -v plymouth-set-default-theme >/dev/null 2>&1; then
  plymouth-set-default-theme vyom-atmosphere || true
fi

# Run mandatory 10-suite build-time CI gate on real container root `/`
python3 -B /usr/bin/vyom-atmos-selftest

echo "=================================================================="
echo "  VYOM OS v5.0.1-atmosphere — Build & 10-Suite Gate PASSED!"
echo "=================================================================="
