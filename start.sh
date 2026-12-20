#!/usr/bin/env bash
# start.sh - starts all of SysPet with one command (C).
# The 3 scripts and the web server run in the background; their PIDs are saved in data/pids
# so stop.sh knows what to stop. Their output goes to data/<name>.log.

cd "$(dirname "$0")"
mkdir -p data

# already running? (a pids file whose first process is still alive)
if [[ -f data/pids ]] && kill -0 "$(head -1 data/pids)" 2>/dev/null; then
    echo "SysPet is already running. Stop it with:  bash stop.sh"
    exit 1
fi
if ss -Htln | grep -q ':8000 '; then
    echo "Port 8000 is busy (another web server?). Close it and try again."
    exit 1
fi
: > data/pids

run() {   # name, command...
    local name=$1; shift
    # setsid: every part gets its own process group, so stop.sh can stop it AND its children (sleep)
    setsid nohup "$@" > "data/$name.log" 2>&1 &
    echo $! >> data/pids
    printf '  %-8s started (pid %s)\n' "$name" "$!"
}

echo "Starting BIMO..."
# the web server first: its port 8000 must already be open when the guard dog learns what is "normal",
# or the dog barks at our own web server
run web    python3 -m http.server 8000
sleep 1
run senses bash collector/collect.sh
run brain  bash brain/brain.sh
run guard  bash guard/guard.sh

# did every part survive its first second?
sleep 1
for pid in $(cat data/pids); do
    if ! kill -0 "$pid" 2>/dev/null; then
        echo "  !! pid $pid stopped at once. Look at the logs in data/*.log, then: bash stop.sh; bash start.sh"
    fi
done

echo
echo "Open      http://localhost:8000/web/"
echo "Report    http://localhost:8000/web/report.html   (or: bash report.sh)"
echo "Logs      tail -f data/senses.log"
echo "Stop      bash stop.sh"
