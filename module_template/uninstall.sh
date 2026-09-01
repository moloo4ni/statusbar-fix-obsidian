#!/system/bin/sh

# Restore the Phh Treble padding props that service.sh backed up on first
# boot, so the device returns to its pre-module state after uninstall.
BACKUP_DIR="/data/adb/statusbar-fix-obsidian"
BACKUP="$BACKUP_DIR/phh_props.bak"

if [ -f "$BACKUP" ]; then
    while IFS='=' read -r p v; do
        [ -n "$p" ] && [ -n "$v" ] || continue
        if command -v resetprop > /dev/null 2>&1; then
            resetprop -p "$p" "$v"
        else
            setprop "$p" "$v"
        fi
    done < "$BACKUP"
fi

rm -rf "$BACKUP_DIR"
