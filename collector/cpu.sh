#!/usr/bin/env bash
# cpu.sh - step 2 (A): print the CPU usage every 5 seconds.
#
# The first line of /proc/stat counts how long the CPUs spent in each state since boot:
#     cpu  user nice system idle iowait irq softirq steal
# These numbers only grow, so ONE reading means nothing. We read twice and compare:
#     CPU % = (how much "busy" time grew) * 100 / (how much "total" time grew)

read_cpu() {
    read -r _ user nice system idle iowait irq softirq steal _ < /proc/stat
    total=$(( user + nice + system + idle + iowait + irq + softirq + steal ))
    busy=$(( total - idle - iowait ))
}

read_cpu
prev_busy=$busy
prev_total=$total

while true; do
    sleep 5
    read_cpu
    cpu=$(( (busy - prev_busy) * 100 / (total - prev_total) ))
    echo "$(date +%T)  CPU ${cpu}%"
    prev_busy=$busy
    prev_total=$total
done
