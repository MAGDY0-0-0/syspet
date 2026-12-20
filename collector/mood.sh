# mood.sh - turns the numbers into ONE mood (sourced by collect.sh).
# The FIRST rule that matches wins, so the order is the priority:
#     scared > feverish > hungry > tired > worried > sleeping > happy
# (worried comes from the brain: a problem that has NOT happened yet)

decide_mood() {
    mood=happy
    reason="everything is below the limits"

    # the guard dog writes "epoch|message" in guard.txt when it barks
    guard_epoch=0
    [[ -f $DATA/guard.txt ]] && IFS='|' read -r guard_epoch guard_msg < "$DATA/guard.txt"

    # the brain writes "epoch|ok or worried|message" in brain.txt every minute
    brain_epoch=0
    [[ -f $DATA/brain.txt ]] && IFS='|' read -r brain_epoch brain_status brain_msg < "$DATA/brain.txt"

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
    elif [[ $brain_status == worried ]] && (( epoch - brain_epoch < 180 )); then
        mood=worried;  reason="brain: $brain_msg"
    elif (( quiet_seconds >= SLEEP_MINUTES * 60 )); then
        mood=sleeping; reason="CPU under $SLEEP_CPU% for $SLEEP_MINUTES minutes"
    fi
    reason=${reason//[\"\\]/}     # no " or \ : a program name with them would break state.json
}

# write an alert only when the mood CHANGES (not every 5 seconds)
alert_if_changed() {
    if [[ $mood != "$last_mood" ]]; then
        # the guard dog already wrote its bark in alerts.log: don't write "scared" a second time
        [[ $mood == scared ]] || echo "$epoch|$time|$mood|$reason" >> "$DATA/alerts.log"
        echo ">>> ALERT: BIMO is now $mood ($reason)"
        last_mood=$mood
    fi
}
