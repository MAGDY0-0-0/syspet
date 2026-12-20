#!/usr/bin/env bash
# limits.sh - how we chose the limits in DESIGN.md (section B), from OUR history.csv.
# It keeps the calm readings (happy or sleeping = nothing was wrong) and prints, for CPU, load and
# processes: the median, the value 99 % of readings are under, and the highest. Plus the free disk range.
# We used the readings up to 17 Dec, before the stress tests of 18 Dec.
# Usage:  bash tools/limits.sh [until-date]      the numbers in DESIGN.md:  bash tools/limits.sh 2026-12-17

cd "$(dirname "$0")/.."
until=${1:-9999-12-31}

calm=$(tr -d '\0' < data/history.csv | awk -F, -v until="$until" 'NR > 1 && $2 ~ /^[0-9]+$/ && substr($1, 1, 10) <= until && $8 ~ /^(happy|sleeping)$/')
n=$(wc -l <<< "$calm")
echo "$n calm readings, from $(head -1 <<< "$calm" | cut -c1-10) to $(tail -n 1 <<< "$calm" | cut -c1-10)"
echo

stats() {   # column number, name: sort that column, then pick the middle, the 99 % line and the last
    cut -d, -f"$1" <<< "$calm" | sort -n | awk -v name="$2" '{ v[NR] = $1 }
        END { printf "%-10s median %-6s 99%% under %-6s highest %s\n", name, v[int(NR / 2) + 1], v[int(NR * 0.99)], v[NR] }'
}
stats 3 "CPU %"
stats 6 "load"
stats 7 "processes"
# free disk: all readings (when the disk was nearly full BIMO was hungry, not calm)
tr -d '\0' < data/history.csv | awk -F, -v until="$until" 'NR > 1 && $2 ~ /^[0-9]+$/ && substr($1, 1, 10) <= until { print $5 }' |
    sort -n | awk '{ v[NR] = $1 } END { printf "%-10s from %s MB down to %s MB (all readings)\n", "free disk", v[NR], v[1] }'
