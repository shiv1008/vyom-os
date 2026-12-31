#!/usr/bin/env bash
set -euo pipefail
source /usr/libexec/vyom-compat/common.sh
target="$1"
vyom_touch_activity android
if ! command -v waydroid >/dev/null 2>&1; then
    echo "vyom-compat: Waydroid is not installed." >&2
    exit 127
fi
waydroid session start >/dev/null 2>&1 &
sleep 1
exec waydroid app install "$target"
