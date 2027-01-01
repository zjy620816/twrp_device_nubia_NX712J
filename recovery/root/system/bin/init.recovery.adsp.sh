#!/system/bin/sh
# Start ADSP remoteproc deterministically in recovery so pmic_glink and
# qti_battery_charger report real battery SOC/voltage instead of 0.
# Taken from the working LineageOS NX712J recovery setup.

log() {
    echo "recovery-adsp: $*" > /dev/kmsg
}

if [ ! -e /firmware/image/adsp.mdt ]; then
    log "WARNING: /firmware/image/adsp.mdt missing"
fi

if [ -w /sys/module/firmware_class/parameters/path ]; then
    printf '%s' /firmware/image > /sys/module/firmware_class/parameters/path 2>/dev/null || log "failed setting firmware_class.path"
fi

for attempt in 1 2 3 4 5; do
    for r in /sys/class/remoteproc/remoteproc*; do
        [ -d "$r" ] || continue
        name=$(cat "$r/name" 2>/dev/null)
        case "$name" in
            *adsp*)
                state=$(cat "$r/state" 2>/dev/null)
                log "found $r name=$name state=$state"
                if [ "$state" != "running" ]; then
                    echo start > "$r/state" 2>&1 || log "echo start failed rc=$?"
                    for w in 1 2 3 4 5; do
                        state=$(cat "$r/state" 2>/dev/null)
                        [ "$state" = "running" ] && break
                        sleep 1
                    done
                    log "after start $r state=$state"
                fi
                for w in 1 2 3 4 5; do
                    if [ -r /sys/class/power_supply/battery/capacity ]; then
                        cap=$(cat /sys/class/power_supply/battery/capacity 2>/dev/null)
                        volt=$(cat /sys/class/power_supply/battery/voltage_now 2>/dev/null)
                        log "battery ready: capacity=$cap voltage_now=$volt"
                        exit 0
                    fi
                    sleep 1
                done
                log "battery sysfs not ready after adsp start"
                exit 0
                ;;
        esac
    done
    sleep 1
done

log "adsp remoteproc not found"
exit 0
