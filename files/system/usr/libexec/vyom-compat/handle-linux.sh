#!/usr/bin/env bash
set -euo pipefail
source /usr/libexec/vyom-compat/common.sh
target="$1"
vyom_touch_activity linux
case "${target,,}" in
    *.flatpakref)
        exec flatpak install --user -y "$target"
        ;;
    *.appimage)
        chmod +x "$target" 2>/dev/null || true
        exec "$target"
        ;;
    *.py)
        exec python3 "$target"
        ;;
    *.sh)
        exec bash "$target"
        ;;
    *)
        exec "$target"
        ;;
esac
