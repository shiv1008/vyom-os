#!/usr/bin/env bash
set -euo pipefail
source /usr/libexec/vyom-compat/common.sh
target="$1"
vyom_touch_activity linux
if command -v ark >/dev/null 2>&1; then
    exec ark "$target"
else
    exec xdg-open "$target"
fi
