#!/usr/bin/env bash
set -euo pipefail

VYOM_CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/vyom-os"
VYOM_STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/vyom-os"
mkdir -p "$VYOM_CACHE_DIR" "$VYOM_STATE_DIR"

vyom_touch_activity() {
    local layer="${1:-linux}"
    date +%s > "$VYOM_CACHE_DIR/last_active_${layer}"
}
