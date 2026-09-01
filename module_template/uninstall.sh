#!/system/bin/sh
MODDIR=${0%/*}

# Restore the Phh Treble padding props that service.sh backed up on first
# boot, so the device returns to its pre-module state after uninstall.
BACKUP="$MODDIR/phh_props.bak"

[ -f "$BACKUP" ] || exit 0

while IFS='=' read -r p v; do
    [ -n "$p" ] && [ -n "$v" ] || continue
    if command -v resetprop > /dev/null 2>&1; then
        resetprop -p "$p" "$v"
    else
        setprop "$p" "$v"
    fi
done < "$BACKUP"
