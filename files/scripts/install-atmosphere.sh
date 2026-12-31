#!/usr/bin/env bash
set -euo pipefail

echo "=== Vyom OS v1.1 — Cosmic Dual-Mode Build Installer ==="

rm -f /etc/xdg/autostart/vyom-atmosphere*.desktop /usr/bin/vyom-atmosphere* 2>/dev/null || true

chmod 0755     /usr/bin/vyom-open     /usr/bin/vyom-cosmic-shell     /usr/bin/vyom-cosmic-toggle     /usr/bin/vyom-privacy-curtain     /usr/bin/vyom-world-switch     /usr/bin/vyom-reaper     /usr/bin/vyom-hw-tune     /usr/bin/vyom-doctor     /usr/share/vyom-cosmic/vyom_cosmic_shell.py     /usr/libexec/vyom-compat/*.sh

if command -v plymouth-set-default-theme >/dev/null 2>&1; then
    plymouth-set-default-theme vyom-cosmic || true
fi

if command -v systemctl >/dev/null 2>&1; then
    systemctl --global enable vyom-reaper.timer 2>/dev/null || true
fi

echo "--- Running Vyom OS v1.1 Dual-Mode Self-Test Suite ---"
/usr/bin/vyom-doctor --check-install

PYTHONDONTWRITEBYTECODE=1 python3 -B -c "
import py_compile
py_compile.compile('/usr/bin/vyom-open', doraise=True)
py_compile.compile('/usr/share/vyom-cosmic/vyom_cosmic_shell.py', doraise=True)
"
rm -rf /usr/bin/__pycache__ /usr/share/vyom-cosmic/__pycache__ 2>/dev/null || true

bash -n     /usr/bin/vyom-cosmic-shell     /usr/bin/vyom-cosmic-toggle     /usr/bin/vyom-privacy-curtain     /usr/bin/vyom-world-switch     /usr/bin/vyom-reaper     /usr/bin/vyom-hw-tune     /usr/bin/vyom-doctor     /usr/libexec/vyom-compat/*.sh     /etc/profile.d/99-vyom-hw-tier.sh

TMP_SMOKE="$(mktemp -d)"
trap 'rm -rf "$TMP_SMOKE"' EXIT
printf 'MZ' > "$TMP_SMOKE/app.exe"
printf 'PK' > "$TMP_SMOKE/app.apk"
/usr/bin/vyom-open --dry-run "$TMP_SMOKE/app.exe" | grep -q '"windows-bottles"'
/usr/bin/vyom-open --dry-run "$TMP_SMOKE/app.apk" | grep -q '"android-waydroid"'
/usr/bin/vyom-hw-tune --json | grep -q '"tier":'
/usr/bin/vyom-reaper --status | grep -q 'vyom-reaper:'

echo "=== ALL VYOM OS v1.1 DUAL-MODE SELF-TESTS PASSED ==="
