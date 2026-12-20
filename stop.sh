#!/usr/bin/env bash
# stop.sh - stops everything start.sh started (C).

cd "$(dirname "$0")"
if [[ ! -f data/pids ]]; then
    echo "SysPet is not running."
    exit 0
fi
# "kill -- -PID" stops the whole process group: the script and the sleep it is waiting for.
# (killing only the script is not enough: bash waits for its "sleep 10" before it dies)
while read -r pid; do
    kill -- "-$pid" 2>/dev/null && echo "  stopped pid $pid"
done < data/pids
rm data/pids
echo "BIMO is resting. Start again with:  bash start.sh"
