#!/usr/bin/env bash
# collect.sh - the SENSES of SysPet (A).
# Every 5 seconds: read 5 numbers from Linux, decide BIMO's mood,
# add one line to data/history.csv, write data/state.json (the web page reads it),
# and write an alert in data/alerts.log when the mood changes.

cd "$(dirname "$0")"
DATA=../data
source ../syspet.conf      # the limits
source mood.sh             # decide_mood and alert_if_changed

# The disk we watch: on Windows + WSL the real drive C:, on Linux the main disk.
if [[ -d /mnt/c/Windows ]]; then DISK=/mnt/c; else DISK=/; fi

# CPU: /proc/stat counts CPU time since boot -> we keep "busy" and "total"
read_cpu() {
    read -r _ user nice system idle iowait irq softirq steal _ < /proc/stat
    total=$(( user + nice + system + idle + iowait + irq + softirq + steal ))
    busy=$(( total - idle - iowait ))
}

# Memory: used % = (MemTotal - MemAvailable) * 100 / MemTotal
read_mem() {
    awk '/^MemTotal:/ { t = $2 } /^MemAvailable:/ { a = $2 } END { printf "%d", (t - a) * 100 / t }' /proc/meminfo
}

# Disk: df -P prints a fixed format; on line 2, column 4 = free space in KB
read_disk() {
    df -Pk "$DISK" | awk 'NR == 2 { printf "%d", $4 / 1024 }'
}

# Load: the first number in /proc/loadavg (average over 1 minute)
read_load() {
    cut -d' ' -f1 /proc/loadavg
}

# Processes: one folder per process in /proc, named by its number
count_procs() {
    ls -d /proc/[0-9]* | wc -l
}

# Network: /proc/net/dev counts bytes received (column 1) and sent (column 9) since boot,
# for every network card except lo (the computer talking to itself)
read_net() {
    awk 'NR > 2 { split($0, a, ":"); if (a[1] ~ /lo$/) next; split(a[2], f, " "); s += f[1] + f[9] }
         END { printf "%d", s }' /proc/net/dev
}

mkdir -p "$DATA"
if [[ ! -f $DATA/history.csv ]]; then
    echo "time,epoch,cpu,mem,disk_free_mb,load1,procs,mood" > "$DATA/history.csv"
fi

# the size of the machine, read once: the page shows "3.2 of 7.6 GB" and how full the disk is
cores=$(nproc)
mem_total_mb=$(awk '/^MemTotal:/ { printf "%d", $2 / 1024 }' /proc/meminfo)
disk_total_mb=$(df -Pk "$DISK" | awk 'NR == 2 { printf "%d", $2 / 1024 }')

read_cpu
prev_busy=$busy
prev_total=$total
prev_net=$(read_net)
quiet_since=$(date +%s)
# the mood before this start: a restart alone is not a mood change
last_mood=$(sed -n 's/.*"mood": "\([a-z]*\)".*/\1/p' "$DATA/state.json" 2>/dev/null)
# asleep before the restart: keep sleeping while the CPU stays quiet (the restart is not "waking up")
[[ $last_mood == sleeping ]] && quiet_since=$(( quiet_since - SLEEP_MINUTES * 60 ))

while true; do
    sleep "$INTERVAL"
    read_cpu
    cpu=$(( (busy - prev_busy) * 100 / (total - prev_total) ))
    prev_busy=$busy
    prev_total=$total

    mem=$(read_mem)
    disk=$(read_disk)
    load=$(read_load)
    procs=$(count_procs)
    net_now=$(read_net)
    net_kbs=$(( (net_now - prev_net) / 1024 / INTERVAL ))     # KB per second, sent + received
    prev_net=$net_now
    time=$(date '+%F %T')
    epoch=$(date +%s)

    # how long has the CPU been quiet? (for the sleeping mood)
    if (( cpu >= SLEEP_CPU )); then quiet_since=$epoch; fi
    quiet_seconds=$(( epoch - quiet_since ))

    decide_mood
    alert_if_changed

    echo "$time,$epoch,$cpu,$mem,$disk,$load,$procs,$mood" >> "$DATA/history.csv"
    echo "{\"epoch\": $epoch, \"cpu\": $cpu, \"mem\": $mem, \"disk_free_mb\": $disk, \"load1\": $load, \"procs\": $procs, \"net_kbs\": $net_kbs, \"cores\": $cores, \"mem_total_mb\": $mem_total_mb, \"disk_total_mb\": $disk_total_mb, \"mood\": \"$mood\", \"reason\": \"$reason\"}" > "$DATA/state.tmp"
    mv "$DATA/state.tmp" "$DATA/state.json"     # mv is one step: the page never reads a half-written file
    echo "$time  cpu=$cpu%  mem=$mem%  disk_free=${disk}MB  load=$load  procs=$procs  -> $mood"
done
