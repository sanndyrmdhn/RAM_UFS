#!/system/bin/sh
# Target: Universal devices, RAM >= 4 GB, Android 12+ (SDK >= 31)
SDK=$(getprop ro.build.version.sdk)
[ -n "$SDK" ] && [ "$SDK" -ge 31 ] 2>/dev/null || exit 0

while [ "$(getprop sys.boot_completed)" != "1" ]; do
    sleep 3
done

# Helper: write only if node exists and is writable
w() {
    [ -w "$2" ] && echo "$1" > "$2" 2>/dev/null
}

# Helper: set prop if resetprop is available
rp() {
    command -v resetprop >/dev/null 2>&1 && resetprop "$1" "$2"
}

# Detect total RAM in kB (skip safely if < ~3.5 GB)
MEM_KB=$(awk '/^MemTotal:/ {print $2}' /proc/meminfo 2>/dev/null)
[ -n "$MEM_KB" ] && [ "$MEM_KB" -ge 3500000 ] 2>/dev/null || exit 0

# Auto-detect primary storage block device (UFS: sda, eMMC: mmcblk0)
for dev in sda mmcblk0; do
    Q="/sys/block/$dev/queue"
    [ -d "$Q" ] || continue

    if [ -r "$Q/scheduler" ]; then
        if grep -qw "deadline" "$Q/scheduler"; then
            w deadline "$Q/scheduler"
        elif grep -qw "mq-deadline" "$Q/scheduler"; then
            w mq-deadline "$Q/scheduler"
        fi
    fi

    w 512 "$Q/read_ahead_kb"
    w 128 "$Q/nr_requests"
    w 0 "$Q/iostats"
    w 0 "$Q/add_random"
    w 0 "$Q/nomerges"
    w 2 "$Q/rq_affinity"

    # Deadline-specific tunables (applied only if writable)
    w 250 "$Q/iosched/read_expire"
    w 10 "$Q/iosched/writes_starved"
    w 10 "$Q/iosched/fifo_batch"
    break
done

# System Writeback
w 500 /proc/sys/vm/dirty_writeback_centisecs
w 10 /proc/sys/vm/dirty_ratio
w 3 /proc/sys/vm/dirty_background_ratio

# Common VM defaults
w 0 /proc/sys/vm/page-cluster
w 0 /proc/sys/vm/overcommit_memory
w 0 /proc/sys/vm/zone_reclaim_mode

# Dynamic RAM & Dalvik VM scaling (4 GB / 6 GB / 8 GB+)
if [ "$MEM_KB" -lt 5000000 ]; then
    # ~4 GB RAM
    w 80 /proc/sys/vm/swappiness
    w 100 /proc/sys/vm/vfs_cache_pressure
    w 49152 /proc/sys/vm/min_free_kbytes
    w 24576 /proc/sys/vm/extra_free_kbytes
    rp dalvik.vm.heapstartsize 8m
    rp dalvik.vm.heapgrowthlimit 192m
    rp dalvik.vm.heapsize 384m
    rp dalvik.vm.heaptargetutilization 0.75
    rp dalvik.vm.heapminfree 2m
    rp dalvik.vm.heapmaxfree 8m
elif [ "$MEM_KB" -lt 7000000 ]; then
    # ~6 GB RAM
    w 60 /proc/sys/vm/swappiness
    w 80 /proc/sys/vm/vfs_cache_pressure
    w 65536 /proc/sys/vm/min_free_kbytes
    w 32768 /proc/sys/vm/extra_free_kbytes
    rp dalvik.vm.heapstartsize 16m
    rp dalvik.vm.heapgrowthlimit 256m
    rp dalvik.vm.heapsize 512m
    rp dalvik.vm.heaptargetutilization 0.6
    rp dalvik.vm.heapminfree 4m
    rp dalvik.vm.heapmaxfree 16m
else
    # 8 GB+ RAM
    w 60 /proc/sys/vm/swappiness
    w 60 /proc/sys/vm/vfs_cache_pressure
    w 98304 /proc/sys/vm/min_free_kbytes
    w 49152 /proc/sys/vm/extra_free_kbytes
    rp dalvik.vm.heapstartsize 16m
    rp dalvik.vm.heapgrowthlimit 256m
    rp dalvik.vm.heapsize 512m
    rp dalvik.vm.heaptargetutilization 0.5
    rp dalvik.vm.heapminfree 8m
    rp dalvik.vm.heapmaxfree 32m
fi

# LMK (PSI)
rp ro.lmk.thrashing_limit 50
rp ro.lmk.thrashing_limit_decay 70
rp ro.lmk.swap_free_low_percentage 10
rp ro.lmk.swap_util_max 85
rp ro.lmk.psi_partial_stall_ms 50
rp ro.lmk.psi_complete_stall_ms 100
rp ro.lmk.kill_timeout_ms 100

# Keep GPU acceleration enabled for apps
rp ro.config.avoid_gfx_accel false
