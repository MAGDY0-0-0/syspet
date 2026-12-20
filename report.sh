#!/usr/bin/env bash
# report.sh - the report of the last hour, in the terminal (C).
# It reads data/history.csv and data/alerts.log and prints:
#   min / average / max of every number, how long BIMO spent in each mood, and the alerts.
# The same report with a chart is on the page: http://localhost:8000/web/report.html

cd "$(dirname "$0")"
source syspet.conf          # INTERVAL: seconds between two readings
since=$(( $(date +%s) - 3600 ))

echo "SysPet report: $(date -d "@$since" '+%F %H:%M') to $(date '+%H:%M')"
echo

# history.csv columns: time,epoch,cpu,mem,disk_free_mb,load1,procs,mood
awk -F, -v since="$since" -v step="$INTERVAL" '
    $2 ~ /^[0-9]+$/ && $2 >= since {
        n++
        for (i = 3; i <= 7; i++) {
            sum[i] += $i
            if (n == 1 || $i < min[i]) min[i] = $i
            if (n == 1 || $i > max[i]) max[i] = $i
        }
        mood[$8]++
    }
    END {
        if (n == 0) { print "No data in the last hour. Is BIMO running? (bash start.sh)"; exit }
        split("cpu %,memory %,free disk MB,load,processes", name, ",")
        printf "%-14s %10s %10s %10s\n", "", "min", "average", "max"
        for (i = 3; i <= 7; i++)
            printf "%-14s %10.1f %10.1f %10.1f\n", name[i - 2], min[i], sum[i] / n, max[i]
        printf "\nBIMO felt (%d readings, one every %d s):\n", n, step
        for (m in mood) printf "  %-9s %5.1f min  (%d%%)\n", m, mood[m] * step / 60, mood[m] * 100 / n
    }' data/history.csv

echo
echo "Alerts:"
awk -F'|' -v since="$since" '$1 >= since { printf "  %s  %-8s %s\n", substr($2, 12), $3, $4; n++ }
    END { if (!n) print "  none" }' data/alerts.log 2>/dev/null
