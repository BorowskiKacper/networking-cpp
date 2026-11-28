#!/usr/bin/env bash
# Restore the exact saved settings from perf-on.sh, not assumed power defaults.
# Run as root: sudo ./perf-off.sh
set -uo pipefail
umask 077
STATE_DIR="${STATE_DIR:-/var/tmp/obench-state}"

if [[ $EUID -ne 0 ]]; then
    echo "perf-off: must run as root (try: sudo $0)" >&2
    exit 1
fi
exec 9>"${STATE_DIR}.lock"
flock -n 9 || { echo "perf-off: another perf script is running" >&2; exit 1; }
if [[ ! -e "$STATE_DIR" ]]; then
    echo "perf-off: no saved state; nothing changed"
    exit 0
fi
if [[ ! -r "$STATE_DIR/version" || $(cat "$STATE_DIR/version") != 2 || ! -f "$STATE_DIR/ready" ]]; then
    echo "perf-off: incomplete or unsupported snapshot; retained $STATE_DIR; nothing changed" >&2
    exit 1
fi
if [[ ! -r "$STATE_DIR/boot_id" || $(cat "$STATE_DIR/boot_id") != "$(cat /proc/sys/kernel/random/boot_id)" ]]; then
    echo "perf-off: snapshot is from another boot; retained $STATE_DIR; nothing changed" >&2
    exit 1
fi
# Validate all required files before touching the system.
for group in governors min_freq epp epb cstates irq_affinity irqbalance_was_active; do
    if [[ ! -r "$STATE_DIR/$group" ]]; then
        echo "perf-off: missing snapshot file $group; state retained; nothing changed" >&2
        exit 1
    fi
done
if [[ $(cat "$STATE_DIR/irqbalance_was_active") != [01] ]]; then
    echo "perf-off: invalid irqbalance snapshot; state retained; nothing changed" >&2
    exit 1
fi

echo "== perf-off: restoring saved settings =="
failed=0
restore_group() {
    local group=$1 path old current
    while IFS=$'\t' read -r path old; do
        if current=$(cat "$path" 2>/dev/null) && [[ "$current" == "$old" ]]; then
            continue
        fi
        if [[ ! -e "$path" ]] || ! { echo "$old" > "$path"; } 2>/dev/null; then
            echo "perf-off: failed to restore $path" >&2
            failed=1
        fi
    done < "$STATE_DIR/$group"
}

# Restore governors first because changing them can overwrite energy preferences.
for group in governors min_freq epp epb cstates irq_affinity; do
    restore_group "$group"
done

# Verify after ALL writes, including settings shared between policies or siblings.
for group in governors min_freq epp epb cstates irq_affinity; do
    while IFS=$'\t' read -r path old; do
        if ! current=$(cat "$path" 2>/dev/null) || [[ "$current" != "$old" ]]; then
            echo "perf-off: verification failed for $path (expected $old)" >&2
            failed=1
        fi
    done < "$STATE_DIR/$group"
done

# If restore failed, keep irqbalance stopped until a retry finishes IRQ placement.
if (( ! failed )) && [[ $(cat "$STATE_DIR/irqbalance_was_active") == 1 ]]; then
    if ! systemctl start irqbalance || ! systemctl is-active --quiet irqbalance; then
        echo "perf-off: failed to restart irqbalance" >&2
        failed=1
    fi
fi
if (( failed )); then
    echo "perf-off: restore incomplete; retained $STATE_DIR; fix failures and retry" >&2
    exit 1
fi
if ! rm -rf -- "$STATE_DIR"; then
    echo "perf-off: restored settings, but could not remove $STATE_DIR" >&2
    exit 1
fi
echo "== perf-off: saved settings restored; boot-time CPU isolation is unchanged =="
