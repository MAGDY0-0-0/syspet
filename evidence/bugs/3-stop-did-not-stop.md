# Bug 3: stop.sh said "stopped" but the guard dog kept working (Rawan)

- **What happened:** we ran `bash stop.sh` and then changed a file. A few seconds later a new bark appeared in
  `data/alerts.log`, even though everything was "stopped".
- **What we thought:** stop.sh read the wrong PIDs from `data/pids`.
- **What it really was:** the PIDs were right. `kill PID` sends SIGTERM to the bash script, but bash was
  waiting for its `sleep 10` to finish. Bash only handles the signal **after** the sleep ends, so the guard dog
  could run one more round (up to 10 s) after stop.sh had printed "stopped".
- **The fix:** start.sh starts every part with `setsid`, so each part gets its own process group.
  stop.sh then runs `kill -- -PID` (minus = the whole group), which stops the script **and** its `sleep` at once.
- **How we tested:** `bash start.sh`, then `bash stop.sh`, then one second later
  `pgrep -fa 'collect.sh|guard.sh|brain.sh|http.server'` -> nothing left. Before the fix, the old guard dog
  wrote a bark at 17:14:02, six seconds after stop.sh had "stopped" it.
