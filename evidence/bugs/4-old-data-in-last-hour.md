# Bug 4: the "last hour" chart showed data from a week ago (Magdy)

- **What happened:** after the laptop was off for a few days, the CPU chart on the page was full,
  but BIMO had only been running for 3 minutes.
- **What we thought:** the page was showing a cached old file.
- **What it really was:** brain.sh made `data/last-hour.csv` with `tail -n 720 history.csv`
  (720 lines x 5 s = 1 hour). That is only true when the collector ran without a break. After a break,
  the last 720 lines were mostly from December 10. On the same day we also found a line of zero bytes at
  the end of `history.csv`, left when Windows shut down WSL in the middle of a write.
- **The fix:** keep the lines by **time**, not by count: awk keeps only lines with `epoch >= now - 3600`
  and a number in the epoch column (this also drops the broken line).
  state.json and brain.txt are written to a `.tmp` file first and then renamed with `mv`, which happens in one step,
  so the page never reads a half-written file.
- **How we tested:** on the page, the CPU chart had 719 points before the fix and 36 points (3 minutes) after it.
