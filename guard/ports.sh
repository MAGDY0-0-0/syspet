#!/usr/bin/env bash
# ports.sh - step 3 (B): the guard dog's first check, new listening ports.
#
# ss -Htln lists the TCP (-t) ports that are Listening (-l), as Numbers (-n), with no Header (-H).
# Column 4 is "address:port". A new open port can be a backdoor, so:
#   1. the first time, we remember all open ports (that is "normal")
#   2. every 10 seconds we look again; a port we never saw before -> the dog barks
# We skip 127.x and [::1]: only this machine can reach those.

SEEN=../data/ports.seen

ss -Htln | awk '$4 !~ /^127\.|^\[::1\]/ { print $4 }' | sort -u > "$SEEN"
echo "guard dog: learned $(wc -l < "$SEEN") open ports"

while true; do
    sleep 10
    ss -Htln | awk '$4 !~ /^127\.|^\[::1\]/ { print $4 }' | sort -u > /tmp/ports.now
    for addr in $(comm -13 "$SEEN" /tmp/ports.now); do
        echo "$(date +%T)  WOOF! new listening port: $addr"
    done
    sort -u "$SEEN" /tmp/ports.now -o "$SEEN"
done
