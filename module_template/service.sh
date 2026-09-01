#!/system/bin/sh
MODDIR=${0%/*}

# Wait for boot to complete
until [ "$(getprop sys.boot_completed)" = "1" ]; do
    sleep 1
done

# Phh Treble runtime padding props override our static overlays, so they
# are cleared on every boot. The user's original values are backed up once
# and restored by uninstall.sh when the module is removed.
PROPS="persist.sys.phh.rounded_corners_padding persist.sys.phh.status_bar_padding_top persist.sys.phh.status_bar_padding_start persist.sys.phh.status_bar_padding_end"
BACKUP="$MODDIR/phh_props.bak"

if [ ! -f "$BACKUP" ]; then
    for p in $PROPS; do
        v=$(getprop "$p")
        [ -n "$v" ] && echo "$p=$v" >> "$BACKUP"
    done
    touch "$BACKUP"
fi

for p in $PROPS; do
    if command -v resetprop > /dev/null 2>&1; then
        resetprop -p --delete "$p"
    else
        setprop "$p" ""
    fi
done
