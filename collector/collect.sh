#!/usr/bin/env bash
# collect.sh - the SENSES of SysPet (A).
# Every 5 seconds: read 5 numbers from Linux, add one line to data/history.csv,
# and write the latest numbers to data/state.json (the web page reads it).

DATA=../data
INTERVAL=5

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

mkdir -p "$DATA"
if [[ ! -f $DATA/history.csv ]]; then
    echo "time,epoch,cpu,mem,disk_free_mb,load1,procs" > "$DATA/history.csv"
fi

read_cpu
prev_busy=$busy
prev_total=$total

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
    time=$(date '+%F %T')
    epoch=$(date +%s)

    echo "$time,$epoch,$cpu,$mem,$disk,$load,$procs" >> "$DATA/history.csv"
    echo "{\"epoch\": $epoch, \"cpu\": $cpu, \"mem\": $mem, \"disk_free_mb\": $disk, \"load1\": $load, \"procs\": $procs}" > "$DATA/state.json"
    echo "$time  cpu=$cpu%  mem=$mem%  disk_free=${disk}MB  load=$load  procs=$procs"
done
