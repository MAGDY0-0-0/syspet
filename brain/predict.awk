# predict.awk - the BRAIN of SysPet (A).
# It reads the last minutes of history.csv and draws the best straight line
# (least squares) through 3 numbers: free disk, processes and CPU.
# Then it asks: if the line keeps going, does it cross a limit in the next
# "ahead" minutes?  If yes -> BIMO is worried BEFORE the problem happens.
#
# Variables given with -v by brain.sh:
#   now, window (seconds of history to use), ahead (minutes to look ahead),
#   disk_limit, procs_limit, cpu_limit (the same limits as syspet.conf)
#
# Output, one line:  epoch|status|message      (status = ok or worried)

BEGIN { FS = "," }

# history.csv columns: time,epoch,cpu,mem,disk_free_mb,load1,procs,mood
$2 ~ /^[0-9]+$/ && $2 >= now - window {
    x = ($2 - now) / 60              # minutes before now (0 = now, -10 = 10 min ago)
    n++;  sx += x;  sxx += x * x
    sy["disk"]  += $5;  sxy["disk"]  += x * $5
    sy["procs"] += $7;  sxy["procs"] += x * $7
    sy["cpu"]   += $3;  sxy["cpu"]   += x * $3
    seen("disk", $5);  seen("procs", $7);  seen("cpu", $3)
    if (x >= -1) recent_n++                    # the last minute: what is REALLY happening now
    if (n == 1) oldest = $2
    newest = $2
}

# smallest, biggest and last-minute total of k
function seen(k, v) {
    if (n == 1 || v < lo[k]) lo[k] = v
    if (n == 1 || v > hi[k]) hi[k] = v
    if (x >= -1) recent[k] += v
}

# fit(k): the line y = base + slope * x
#   slope = how much k changes every minute
#   base  = the value of the line now (x = 0)
# agree: the last minute of real readings must be near the line. After a short spike
# (600 processes for 30 s, then back to 40) the line still points up, but "now" is far below it.
function fit(k) {
    slope = (n * sxy[k] - sx * sy[k]) / (n * sxx - sx * sx)
    base  = (sy[k] - slope * sx) / n
    now_v = recent_n ? recent[k] / recent_n : base
    agree = (now_v - base) ^ 2 <= ((hi[k] - lo[k]) * 0.25) ^ 2
}

# remember the problem that comes first
function maybe(minutes, text) {
    if (minutes > 0 && minutes <= ahead && (best == "" || minutes < best)) {
        best = minutes;  problem = text
    }
}

END {
    # the newest reading must be fresh: after a stop, old lines must not look like "now"
    if (n && now - newest > 60) {
        printf "%d|ok|learning: no new reading for %d min\n", now, (now - newest) / 60
        exit
    }
    if (n < 2 || newest - oldest < 300) {
        printf "%d|ok|learning: only %d min of data, I need 5\n", now, (newest - oldest) / 60
        exit
    }

    fit("disk")                      # disk is going DOWN -> hungry
    disk_slope = slope
    if (slope < 0 && base > disk_limit && agree)
        maybe((base - disk_limit) / -slope, sprintf("disk will drop under %d MB", disk_limit))

    fit("procs")                     # processes going UP -> feverish
    procs_slope = slope
    if (slope > 0 && base < procs_limit && agree)
        maybe((procs_limit - base) / slope, sprintf("processes will reach %d", procs_limit))

    fit("cpu")                       # CPU going UP -> tired
    cpu_slope = slope
    if (slope > 0 && base < cpu_limit && agree)
        maybe((cpu_limit - base) / slope, sprintf("CPU will reach %d%%", cpu_limit))

    if (problem != "")
        printf "%d|worried|%s in about %d min\n", now, problem, best + 0.5
    else
        printf "%d|ok|trend per min: disk %+.1f MB, procs %+.1f, cpu %+.1f%%\n", now, disk_slope, procs_slope, cpu_slope
}
