# memory.awk - BIMO's MEMORY (A): the worst day of the last 7 days and 3 achievements.
# brain.sh gives it all of history.csv:  time,epoch,cpu,mem,disk_free_mb,load1,procs,mood
# Variables given with -v: now, step (seconds between two readings, INTERVAL)
#
# Output (data/memory.txt), one "name|value" per line:
#   worst|2026-12-17|38|hungry      the day with the most unwell minutes, how many, the most common one
#   no_fever|31.5                   hours BIMO watched since his last fever
#   no_scare|2.0                    hours BIMO watched since the guard dog last barked
#   calm|540                        the longest calm stretch in minutes (happy or sleeping, no break)

BEGIN { FS = "," }

$2 ~ /^[0-9]+$/ && $2 >= now - 7 * 86400 {
    day = substr($1, 1, 10)
    if ($8 ~ /^(tired|hungry|feverish|scared)$/) { bad[day]++; kind[day, $8]++ }

    # watched time since the last fever / bark: only the readings count, not the time BIMO was off
    if ($8 == "feverish") since_fever = 0; else since_fever++
    if ($8 == "scared")   since_scare = 0; else since_scare++

    # calm stretch: happy or sleeping, and no gap (BIMO off) between two readings
    if ($8 ~ /^(happy|sleeping)$/ && last && $2 - last <= 3 * step) calm++
    else calm = ($8 ~ /^(happy|sleeping)$/)
    if (calm > best_calm) best_calm = calm
    last = $2
}

END {
    for (d in bad) if (bad[d] > bad[worst]) worst = d
    if (worst != "") {
        split("tired hungry feverish scared", moods, " ")
        top = moods[1]
        for (i = 2; i <= 4; i++) if (kind[worst, moods[i]] > kind[worst, top]) top = moods[i]
        printf "worst|%s|%d|%s\n", worst, bad[worst] * step / 60 + 0.5, top
    }
    printf "no_fever|%.1f\n", since_fever * step / 3600
    printf "no_scare|%.1f\n", since_scare * step / 3600
    printf "calm|%d\n", best_calm * step / 60
}
