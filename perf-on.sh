#!/usr/bin/env bash
# Switch into benchmark performance mode. Reverse with perf-off.sh.
# Run as root: sudo ./perf-on.sh
set -Eeuo pipefail
shopt -s nullglob
umask 077

# Comma-separated logical CPUs, including unused SMT siblings. Matches GRUB.
PINNED_CORES="${PINNED_CORES:-1,2,3,5,6,7}"
STATE_DIR="${STATE_DIR:-/var/tmp/obench-state}"

if [[ $EUID -ne 0 ]]; then
    echo "perf-on: must run as root (try: sudo $0)" >&2
    exit 1
fi

# Share a lock with perf-off so snapshot, apply and restore cannot overlap.
exec 9>"${STATE_DIR}.lock"
flock -n 9 || { echo "perf-on: another perf script is running" >&2; exit 1; }
if ! mkdir -m 700 -- "$STATE_DIR"; then
    echo "perf-on: state already exists or cannot be created: $STATE_DIR" >&2
    echo "Run perf-off.sh first; refusing to overwrite the original snapshot." >&2
    exit 1
fi
on_error() {
    if [[ -f "$STATE_DIR/ready" ]]; then
        echo "perf-on: stopped after a failure; run perf-off.sh to restore $STATE_DIR" >&2
    else
        # All snapshots precede changes, so an incomplete snapshot is disposable.
        rm -rf -- "$STATE_DIR"
        echo "perf-on: snapshot failed; no system settings changed" >&2
    fi
}
trap on_error ERR
trap 'on_error; exit 1' HUP INT TERM

# Build a housekeeping mask from actual online CPUs, not a CPU-count assumption.
# Use the kernel CPU-list interface to avoid fixed-width integer masks.
[[ "$PINNED_CORES" =~ ^[0-9]+(,[0-9]+)*$ ]] || {
    echo "perf-on: PINNED_CORES must be comma-separated CPU numbers" >&2
    false
}
IFS=',' read -ra pinned <<< "$PINNED_CORES"
house_cpus=()
for cpu in /sys/devices/system/cpu/cpu[0-9]*; do
    [[ ! -f "$cpu/online" || $(cat "$cpu/online") == 1 ]] || continue
    id=${cpu##*/cpu}
    excluded=0
    for reserved in "${pinned[@]}"; do
        if (( 10#$reserved == id )); then excluded=1; break; fi
    done
    if (( ! excluded )); then house_cpus+=("$id"); fi
done
((${#house_cpus[@]})) || { echo "perf-on: no housekeeping CPUs remain" >&2; false; }
house_list=$(IFS=,; echo "${house_cpus[*]}")

# Snapshot EVERYTHING before changing anything. Governors can themselves change EPP.
printf '2\n' > "$STATE_DIR/version"
cat /proc/sys/kernel/random/boot_id > "$STATE_DIR/boot_id"
for group in governors min_freq epp epb cstates irq_affinity; do
    : > "$STATE_DIR/$group"
done
save() {
    local group=$1 path=$2 value
    value=$(cat "$path")
    printf '%s\t%s\n' "$path" "$value" >> "$STATE_DIR/$group"
}
for policy in /sys/devices/system/cpu/cpufreq/policy[0-9]*; do
    save governors "$policy/scaling_governor"
    save min_freq "$policy/scaling_min_freq"
    [[ ! -f "$policy/energy_performance_preference" ]] || save epp "$policy/energy_performance_preference"
done
for path in /sys/devices/system/cpu/cpu[0-9]*/power/energy_perf_bias; do
    save epb "$path"
done
for path in /sys/devices/system/cpu/cpu[0-9]*/cpuidle/state*/disable; do
    save cstates "$path"
done
for path in /proc/irq/[0-9]*/smp_affinity_list; do
    [[ ! -w "$path" ]] || save irq_affinity "$path"
done
if systemctl is-active --quiet irqbalance 2>/dev/null; then
    echo 1 > "$STATE_DIR/irqbalance_was_active"
else
    echo 0 > "$STATE_DIR/irqbalance_was_active"
fi
# perf-off never restores an incomplete snapshot.
touch "$STATE_DIR/ready"
echo "== perf-on: entering performance mode =="

# 1. Governor: apply per policy, without assuming all policies started identical.
while IFS=$'\t' read -r path old; do
    echo performance > "$path"
done < "$STATE_DIR/governors"
echo "  governor -> performance"

# 2. Hardware energy preferences. Avoid x86_energy_perf_policy's broader changes.
while IFS=$'\t' read -r path old; do
    echo performance > "$path"
done < "$STATE_DIR/epp"
while IFS=$'\t' read -r path old; do
    echo 0 > "$path"
done < "$STATE_DIR/epb"
echo "  exposed EPP/EPB -> performance"

# 3. Leave the existing turbo setting unchanged.

# 4. Move ordinary device IRQs to housekeeping. Managed IRQs may reject writes.
if [[ $(cat "$STATE_DIR/irqbalance_was_active") == 1 ]]; then
    systemctl stop irqbalance
fi
moved=0
while IFS=$'\t' read -r path old; do
    if { echo "$house_list" > "$path"; } 2>/dev/null; then
        moved=$((moved + 1))
    fi
done < "$STATE_DIR/irq_affinity"
echo "  IRQ affinity -> CPUs $house_list ($moved accepted writes; others best effort)"

# 5. Disable idle states above index 1; leave indices 0 and 1 unchanged.
while IFS=$'\t' read -r path old; do
    state=${path%/disable}
    index=${state##*/state}
    if (( index > 1 )); then echo 1 > "$path"; fi
done < "$STATE_DIR/cstates"
echo "  idle states above index 1 -> disabled"

# 6. Raise each policy's frequency floor to base, respecting its existing cap
# and never lowering an already higher floor.
while IFS=$'\t' read -r path old; do
    policy=${path%/*}
    [[ -r "$policy/base_frequency" ]] || continue
    base=$(cat "$policy/base_frequency")
    cap=$(cat "$policy/scaling_max_freq")
    target=$base
    if (( target > cap )); then target=$cap; fi
    if (( target > old )); then echo "$target" > "$path"; fi
done < "$STATE_DIR/min_freq"
echo "  minimum frequency -> raised where supported"
echo "== perf-on: done; restore with perf-off.sh =="
