#!/system/bin/sh

# Wait for boot to complete
until [ "$(getprop sys.boot_completed)" = "1" ]; do
    sleep 1
done

# Phh Treble runtime padding props override our static overlays, so they
# are cleared on every boot. The user's original values are backed up once
# and restored by uninstall.sh when the module is removed.
PROPS="persist.sys.phh.rounded_corners_padding persist.sys.phh.status_bar_padding_top persist.sys.phh.status_bar_padding_start persist.sys.phh.status_bar_padding_end"

# The backup lives outside the module directory: module updates replace
# /data/adb/modules/<id> wholesale, which would destroy it.
BACKUP_DIR="/data/adb/statusbar-fix-obsidian"
BACKUP="$BACKUP_DIR/phh_props.bak"
mkdir -p "$BACKUP_DIR"

if [ ! -f "$BACKUP" ]; then
    # Build in a temp file and mv into place so an interrupted boot can't
    # freeze a partial backup as complete.
    : > "$BACKUP.tmp"
    for p in $PROPS; do
        v=$(getprop "$p")
        [ -n "$v" ] && echo "$p=$v" >> "$BACKUP.tmp"
    done
    mv "$BACKUP.tmp" "$BACKUP"
fi

for p in $PROPS; do
    if command -v resetprop > /dev/null 2>&1; then
        resetprop -p --delete "$p"
    else
        setprop "$p" ""
    fi
done
