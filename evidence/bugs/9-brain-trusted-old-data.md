# Bug 9: after a stop, the brain read old lines as if they were "now" (Magdy)

- **Found by:** the second review of the project (an AI reviewer, see `AI_LOG.md`), then checked by us.
- **What happened:** `predict.awk` takes the last 30 minutes **before the newest line** of `history.csv`.
  If the senses stop (crash, or only the brain is running), the newest line gets older and older, but the
  brain still draws its line through it and says "trend per min: ..." as if those readings were from now.
- **How we saw it:** we gave `predict.awk` the same `history.csv` with `now` set 10 minutes later.
  Before the fix it printed the same trend as now. After the fix:
  `learning: no new reading for 10 min`.
- **The fix:** in `END`, if the newest reading is more than 60 seconds old, the brain says it is learning
  and makes no prediction. 60 s = 12 readings missed, so one slow reading does not trigger it.
- **Why it matters:** `mood.sh` trusts a "worried" answer for 180 s. A prediction from old data could make
  BIMO worried about something that is not happening anymore.
