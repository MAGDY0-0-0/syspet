#!/usr/bin/env bash
# brain.sh - runs predict.awk every minute and saves the answer in data/brain.txt (A).
# It also writes data/last-hour.csv (for the page's charts) and data/memory.txt (memory.awk).
# collect.sh reads brain.txt: if it says "worried", BIMO becomes worried.

cd "$(dirname "$0")"
DATA=../data
source ../syspet.conf

while true; do
    # only the last lines matter: one line every INTERVAL seconds for BRAIN_WINDOW minutes
    lines=$(( BRAIN_WINDOW * 60 / INTERVAL + 20 ))
    tail -n "$lines" "$DATA/history.csv" |
        awk -v now="$(date +%s)" -v window=$(( BRAIN_WINDOW * 60 )) -v ahead="$BRAIN_AHEAD" \
            -v disk_limit="$DISK_HUNGRY_MB" -v procs_limit="$PROCS_FEVER" -v cpu_limit="$CPU_TIRED" \
            -f predict.awk > "$DATA/brain.tmp"
    mv "$DATA/brain.tmp" "$DATA/brain.txt"     # mv is one step, so collect.sh never reads half a file
    # keep the last hour in a small file: the page draws its charts from it
    # (by time, not by line count: after a break the old lines are not "the last hour")
    { head -1 "$DATA/history.csv"
      tail -n $(( 3600 / INTERVAL )) "$DATA/history.csv" | awk -F, -v since=$(( $(date +%s) - 3600 )) '$2 ~ /^[0-9]+$/ && $2 >= since'
    } > "$DATA/last-hour.tmp"
    mv "$DATA/last-hour.tmp" "$DATA/last-hour.csv"
    # BIMO's memory: the worst day of the last 7 days and his achievements
    awk -v now="$(date +%s)" -v step="$INTERVAL" -f memory.awk "$DATA/history.csv" > "$DATA/memory.tmp"
    mv "$DATA/memory.tmp" "$DATA/memory.txt"
    echo "$(date '+%F %T')  $(cut -d'|' -f2- "$DATA/brain.txt")"
    sleep "$BRAIN_EVERY"
done
