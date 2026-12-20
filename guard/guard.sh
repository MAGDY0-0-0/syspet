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
        while read -r what; do bark "$what"; done < <(
            awk 'NR == FNR { seen[$2] = $1; next }
                 ($2 in seen) && seen[$2] != $1 { print "file changed: " $2 }
                 !($2 in seen) && $2 ~ /^watched\// { print "new file: " $2 }' "$G/files.seen" "$G/files.now")
    fi
    mv "$G/files.now" "$G/files.seen"
}

# 3. FAILED LOGINS: count the lines of wrong passwords in auth.log; more than last time = someone failed
check_logins() {
    [[ -r /var/log/auth.log ]] || return
    count=$(grep -cE "authentication failure|Failed password" /var/log/auth.log)
    if [[ -n ${last_count:-} ]] && (( count > last_count )); then
        bark "$(( count - last_count )) failed login(s)"
    fi
    last_count=$count
}

# 4. CPU HOGS: a program NOT in allowlist.txt above 80 % CPU for 18 rounds (3 minutes)
declare -A strikes
check_hogs() {
    while read -r pid cpu name; do
        (( ${cpu%.*} >= 80 )) || continue
        grep -qx "$name" allowlist.txt && continue
        strikes[$pid]=$(( ${strikes[$pid]:-0} + 1 ))
        if (( strikes[$pid] == 18 )); then
            bark "unknown program '$name' (pid $pid) used ${cpu}% CPU for 3 minutes"
        fi
    done < <(ps -eo pid=,%cpu=,comm= --sort=-%cpu | head -5)
}

echo "guard dog started: 4 checks every 10 seconds"
rounds=0
while true; do
    check_ports
    check_files
    check_logins
    check_hogs
    # heartbeat for the page: "epoch|rounds|barks" -> the guard panel shows the dog is on duty
    rounds=$(( rounds + 1 ))
    echo "$(date +%s)|$rounds|$barks" > "$DATA/guard-ok.txt"
    sleep 10
done
