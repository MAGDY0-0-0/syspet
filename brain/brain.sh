#!/usr/bin/env bash
# brain.sh - runs predict.awk every minute and saves the answer in data/brain.txt (A).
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
    echo "$(date '+%F %T')  $(cut -d'|' -f2- "$DATA/brain.txt")"
    sleep "$BRAIN_EVERY"
done
