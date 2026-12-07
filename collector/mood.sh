# mood.sh - turns the numbers into ONE mood (sourced by collect.sh).
# The FIRST rule that matches wins, so the order is the priority:
#     scared > feverish > hungry > tired > sleeping > happy
# (worried comes later, from the brain)

decide_mood() {
    mood=happy
    reason="everything is below the limits"

    # the guard dog writes "epoch|message" in guard.txt when it barks
    guard_epoch=0
    [[ -f $DATA/guard.txt ]] && IFS='|' read -r guard_epoch guard_msg < "$DATA/guard.txt"

    if (( epoch - guard_epoch < 60 )); then
        mood=scared;   reason="guard dog: $guard_msg"
    elif (( procs >= PROCS_FEVER )); then
        mood=feverish; reason="$procs processes >= $PROCS_FEVER"
    elif (( disk < DISK_HUNGRY_MB )); then
        mood=hungry;   reason="only $disk MB free < $DISK_HUNGRY_MB MB"
    elif (( cpu >= CPU_TIRED )); then
        mood=tired;    reason="CPU $cpu% >= $CPU_TIRED%"
    elif (( ${load%.*} >= LOAD_TIRED )); then
        mood=tired;    reason="load $load >= $LOAD_TIRED"
    elif (( quiet_seconds >= SLEEP_MINUTES * 60 )); then
        mood=sleeping; reason="CPU under $SLEEP_CPU% for $SLEEP_MINUTES minutes"
    fi
}

# write an alert only when the mood CHANGES (not every 5 seconds)
alert_if_changed() {
    if [[ $mood != "$last_mood" ]]; then
        echo "$epoch|$time|$mood|$reason" >> "$DATA/alerts.log"
        echo ">>> ALERT: BIMO is now $mood ($reason)"
        last_mood=$mood
    fi
}
