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

bark() {
    echo "$(date +%s)|$(date '+%F %T')|scared|guard dog: $1" >> "$DATA/alerts.log"
    echo "$(date +%s)|$1" > "$DATA/guard.txt"
    echo "$(date +%T)  WOOF! $1"
}

# 1. NEW OPEN PORTS: ss lists listening TCP ports; we skip 127.x (only this computer can reach them)
check_ports() {
    ss -Htln | awk '$4 !~ /^127\.|^\[::1\]/ { print $4 }' | sort -u > "$G/ports.now"
    if [[ -f $G/ports.seen ]]; then
        for addr in $(comm -13 "$G/ports.seen" "$G/ports.now"); do
            bark "new open port $addr"
        done
        sort -u "$G/ports.now" "$G/ports.seen" -o "$G/ports.seen"
    else
        cp "$G/ports.now" "$G/ports.seen"     # first round: this is "normal"
    fi
}

# 2. CHANGED FILES: sha256sum = a fingerprint; one changed letter = a different fingerprint
check_files() {
    sha256sum /etc/passwd /etc/hosts watched/* 2>/dev/null | sort > "$G/files.now"
    if [[ -f $G/files.seen ]]; then
        for file in $(comm -13 "$G/files.seen" "$G/files.now" | awk '{ print $2 }'); do
            bark "file changed: $file"
        done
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
while true; do
    check_ports
    check_files
    check_logins
    check_hogs
    sleep 10
done
#hiiiiiii

