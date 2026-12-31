# Vyom OS v1.1 — Export detected hardware tier for Cosmic Shell auto-tuning
if [ -x /usr/bin/vyom-hw-tune ]; then
    VYOM_HW_TIER="$(/usr/bin/vyom-hw-tune --print 2>/dev/null || echo balanced)"
    export VYOM_HW_TIER
    if [ "$VYOM_HW_TIER" = "vm-fast" ]; then
        export QT_QUICK_BACKEND="${QT_QUICK_BACKEND:-software}"
    fi
fi
