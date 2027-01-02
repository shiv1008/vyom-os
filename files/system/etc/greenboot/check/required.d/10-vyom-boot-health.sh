#!/usr/bin/env bash
# Vyom OS 4.4 — Greenboot Mandatory Boot Health Check
set -euo pipefail
for bin in /usr/bin/vyom-doctor /usr/bin/vyom-migrate /usr/bin/vyom-apply-layout /usr/bin/plasmashell /usr/bin/bootc; do
  if [ ! -x "$bin" ]; then
    echo "VYOM SENTINEL FAIL: Critical binary missing: $bin" >&2
    exit 1
  fi
done
if [ ! -f /usr/share/plasma/desktoptheme/VyomObsidian/widgets/panel-background.svg ]; then
  echo "VYOM SENTINEL FAIL: Core VyomObsidian Plasma theme missing" >&2
  exit 1
fi
if ! systemctl is-active --quiet dbus-broker.service && ! systemctl is-active --quiet dbus.service; then
  echo "VYOM SENTINEL FAIL: System D-Bus is not active" >&2
  exit 1
fi
echo "VYOM SENTINEL PASS: Core Vyom OS 4.4 runtime integrity verified."
exit 0
