#!/usr/bin/env bash
set -euo pipefail
source /usr/libexec/vyom-compat/common.sh
target="$1"
vyom_touch_activity windows
if command -v flatpak >/dev/null 2>&1 && flatpak info com.usebottles.bottles >/dev/null 2>&1; then
    exec flatpak run com.usebottles.bottles "$target"
elif command -v bottles-cli >/dev/null 2>&1; then
    exec bottles-cli run -e "$target"
else
    echo "vyom-compat: Bottles is not installed yet. Run: flatpak install flathub com.usebottles.bottles" >&2
    exit 127
fi
