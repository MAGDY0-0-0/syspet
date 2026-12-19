# Bug 10: every start wrote "Calmed down" in the alerts (Magdy)

- **Found by:** the second review (an AI reviewer, see `AI_LOG.md`); `alerts.log` proved it.
- **What happened:** `alerts.log` had a `happy | everything is below the limits` line at every start
  (18:25:16, 18:49:27 and 01:19:20 on 18-19 Dec), and the page showed "Calmed down" although nothing
  had been wrong.
- **What it really was:** `collect.sh` started with `last_mood=""`. The first mood is never equal to
  "nothing", so `alert_if_changed` saw a change at every start.
- **First fix:** `last_mood` starts with the mood saved in `data/state.json` from the last run.
- **Then a second case:** BIMO was **sleeping** before the restart. The restart reset the
  "quiet for 3 minutes" timer, so the first mood was happy, and the alert said BIMO woke up
  (00:03:41 on 20 Dec). Nobody had touched the computer.
- **Second fix:** if the saved mood is sleeping, the timer starts 3 minutes back. If the CPU is still
  quiet BIMO keeps sleeping; if it is busy, he really wakes up and that alert is true.
- **How we tested:** waited until BIMO was sleeping, ran `bash stop.sh; bash start.sh`, waited 30 s:
  no new line in `alerts.log`, and the mood was still sleeping.
