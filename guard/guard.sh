#!/usr/bin/env bash
# guard.sh - the GUARD DOG of SysPet (B).
# Every 10 seconds it runs 4 checks on our computer. The first round learns what is
# "normal". When something new or strange appears, the dog BARKS:
#   - a line in data/alerts.log
#   - data/guard.txt "epoch|message"  -> the senses make BIMO scared for 60 seconds

cd "$(dirname "$0")"
DATA=../data
G=$DATA/guard            # where the dog remembers what is normal
mkdir -p "$G"
rm -f "$G/cpu.seen"      # CPU seconds from an old run would give wrong numbers

barks=0
bark() {
    barks=$(( barks + 1 ))
    echo "$(date +%s)|$(date '+%F %T')|scared|guard dog: $1" >> "$DATA/alerts.log"
    echo "$(date +%s)|$1" > "$DATA/guard.txt"
    echo "$(date +%T)  WOOF! $1"
}

# 1. NEW OPEN PORTS: ss lists listening TCP ports; we skip 127.x (only this computer can reach them)
check_ports() {
    ss -Htln | awk '$4 !~ /^127\.|^\[::1\]/ { print $4 }' | sort -u > "$G/ports.now"
    # first round: nothing to compare with, what is open now is "normal"
    if [[ -f $G/ports.seen ]] && (( rounds > 0 )); then
        for addr in $(comm -13 "$G/ports.seen" "$G/ports.now"); do
            bark "new open port $addr"
        done
    fi
    mv "$G/ports.now" "$G/ports.seen"     # compare with the LAST round: a port that comes back barks again
}

# 2. CHANGED FILES: sha256sum = a fingerprint; one changed letter = a different fingerprint
check_files() {
    sha256sum /etc/passwd /etc/group /etc/hosts watched/* 2>/dev/null | sort > "$G/files.now"
    if [[ -f $G/files.seen ]]; then
        # same name, different fingerprint = changed. A file we never saw before is only
        # "new" (and suspicious) inside watched/ - a file we just ADDED to the list is not a change.
        # A file that was there last round and is gone now was deleted: that barks too.
        while read -r what; do bark "$what"; done < <(
            awk 'NR == FNR { seen[$2] = $1; next }
                 { now[$2] = 1 }
                 ($2 in seen) && seen[$2] != $1 { print "file changed: " $2 }
                 !($2 in seen) && $2 ~ /^watched\// { print "new file: " $2 }
                 END { for (f in seen) if (!(f in now)) print "file removed: " f }' "$G/files.seen" "$G/files.now")
    fi
    mv "$G/files.now" "$G/files.seen"
}

# 3. FAILED LOGINS: count the lines of wrong passwords in auth.log; more than last time = someone failed
#    Some laptops have no auth.log (no rsyslog): then this check can't work, and we SAY so
#    (on the screen and on the page) instead of looking like "no failed logins".
check_logins() {
    if [[ ! -r /var/log/auth.log ]]; then
        (( rounds == 0 )) && echo "WARNING: can't read /var/log/auth.log, the login check is off"
        off=logins; return
    fi
    off=""
    count=$(grep -cE "authentication failure|Failed password" /var/log/auth.log)
    if [[ -n ${last_count:-} ]] && (( count > last_count )); then
        bark "$(( count - last_count )) failed login(s)"
    fi
    last_count=$count
}

# 4. CPU HOGS: a program NOT in allowlist.txt above 80 % CPU for 18 rounds IN A ROW (3 minutes)
#    "times" = the CPU seconds a program used since it started. Used now minus used last round,
#    divided by the seconds between the rounds = how busy it is NOW (ps %cpu is the average
#    over its whole life, so an old program that just went crazy would hide under it).
declare -A strikes
check_hogs() {
    ps -eo pid=,times=,comm= > "$G/cpu.now"
    local gap=$(( SECONDS - cpu_time )); cpu_time=$SECONDS
    local -A busy=()
    if [[ -f $G/cpu.seen ]] && (( gap > 0 )); then
        while read -r pid cpu name; do
            grep -qx "$name" allowlist.txt && continue
            busy[$pid]=$(( ${strikes[$pid]:-0} + 1 ))
            if (( busy[$pid] == 18 )); then
                bark "unknown program '$name' (pid $pid) used ${cpu}% CPU for 3 minutes"
            fi
        done < <(awk -v gap="$gap" 'NR == FNR { before[$1] = $2; next }
                     ($1 in before) { cpu = int(($2 - before[$1]) * 100 / gap)
                                      if (cpu >= 80) print $1, cpu, $3 }' "$G/cpu.seen" "$G/cpu.now")
    fi
    # only the programs busy THIS round keep their strikes: one calm round = back to 0
    strikes=()
    for pid in "${!busy[@]}"; do strikes[$pid]=${busy[$pid]}; done
    mv "$G/cpu.now" "$G/cpu.seen"
}

echo "guard dog started: 4 checks every 10 seconds"
rounds=0
while true; do
    check_ports
    check_files
    check_logins
    check_hogs
    # heartbeat for the page: "epoch|rounds|barks|check that is off" -> the guard panel shows the dog is on duty
    rounds=$(( rounds + 1 ))
    echo "$(date +%s)|$rounds|$barks|$off" > "$DATA/guard-ok.txt"
    sleep 10
done
