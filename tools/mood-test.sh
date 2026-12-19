#!/usr/bin/env bash
# mood-test.sh - makes BIMO tired, feverish and scared on THIS laptop, then writes the results
# in evidence/results-<name>.md (our stress diary).
# Usage:  bash start.sh            (everything must be running)
#         bash tools/mood-test.sh <your-name>

cd "$(dirname "$0")/.."
name=${1:?usage: bash tools/mood-test.sh <your-name>}
out=evidence/results-$name.md

# read one field of data/state.json, for example: field mood
field() { sed -n "s/.*\"$1\": \"\{0,1\}\([^,\"}]*\).*/\1/p" data/state.json; }

if [[ ! -f data/state.json ]] || (( $(date +%s) - $(field epoch) > 15 )); then
    echo "BIMO is not running. Start it first:  bash start.sh"; exit 1
fi
pgrep -f guard/guard.sh > /dev/null || { echo "The guard dog is not running. Start it first:  bash start.sh"; exit 1; }

# hungry is more important than tired and feverish: with a nearly full disk those 2 tests can't pass
source syspet.conf
if (( $(field disk_free_mb) < DISK_HUNGRY_MB )); then
    echo "Your disk has only $(field disk_free_mb) MB free (the limit is $DISK_HUNGRY_MB MB), so BIMO is hungry,"
    echo "and hungry wins over tired and feverish. Free some space, or for this test only lower the limit:"
    echo "    sed -i 's/^DISK_HUNGRY_MB=5000/DISK_HUNGRY_MB=1000/' syspet.conf; bash stop.sh; bash start.sh"
    echo "and put it back after the test:   git checkout syspet.conf; bash stop.sh; bash start.sh"
    exit 1
fi

# wait until BIMO shows a mood from the list (max $2 seconds); sets: took, got
wait_for() {
    local want=$1 max=$2 start=$SECONDS
    while (( SECONDS - start < max )); do
        got=$(field mood)
        [[ " $want " == *" $got "* ]] && break
        sleep 1
    done
    took=$(( SECONDS - start ))
}

# BIMO must be calm before each test
calm() { wait_for "happy sleeping worried hungry" 90; }

rows=()
add_row() {   # mood, what we did, number BIMO saw
    local ok="no"; [[ $got == "$1" ]] && ok="yes"
    rows+=("| $1 | $2 | $got | $ok | $took s | $3 | $(field reason) |")
    echo "  -> BIMO is $got after $took s ($(field reason))"
}

echo "1/3 tired: one 'yes' program per CPU core ($(nproc) cores)"
calm
pids=(); for i in $(seq "$(nproc)"); do yes > /dev/null & pids+=($!); done
wait_for tired 40
add_row tired "\`yes\` x $(nproc) cores" "CPU $(field cpu) %"
kill "${pids[@]}"; wait 2>/dev/null

echo "2/3 feverish: 600 sleeping processes"
calm
pids=(); for i in $(seq 600); do sleep 300 & pids+=($!); done
wait_for feverish 40
add_row feverish "600 x \`sleep 300\`" "$(field procs) processes"
kill "${pids[@]}"; wait 2>/dev/null

echo "3/3 scared: open a new port (4444)"
calm
python3 -m http.server 4444 > /dev/null 2>&1 & pid=$!
wait_for scared 40
add_row scared "new port 4444" "$(field reason | sed 's/guard dog: //')"
kill "$pid"; wait 2>/dev/null

{
    echo "# Stress diary: $name"
    echo
    echo "- Date: $(date '+%F %T')"
    echo "- Computer: $(nproc) CPU cores, $(awk '/MemTotal/ { printf "%.1f", $2 / 1048576 }' /proc/meminfo) GB memory"
    echo "- System: $(. /etc/os-release; echo "$PRETTY_NAME"), kernel $(uname -r)"
    echo "- Limits used: CPU_TIRED=$(grep -o '^CPU_TIRED=[0-9]*' syspet.conf | cut -d= -f2) %, PROCS_FEVER=$(grep -o '^PROCS_FEVER=[0-9]*' syspet.conf | cut -d= -f2)"
    echo
    echo "| Mood wanted | What we did | BIMO showed | Worked? | Time | What BIMO saw | Reason on the page |"
    echo "|---|---|---|---|---|---|---|"
    printf '%s\n' "${rows[@]}"
    echo
    echo "Hungry, worried and sleeping take minutes, so they are done by hand: see \`evidence/test-plan.md\`."
} > "$out"
echo
echo "Saved: $out"
cat "$out"
