# Bug 7: every bark was written twice in alerts.log (Magdy)

- **What happened:** the "Last 5 alerts" list on the page showed the same line two times:
  `scared | guard dog: new open port 0.0.0.0:8000`, both at 17:21:22.
- **What we thought:** two guard dogs were running at the same time.
- **What it really was:** `ps` showed only one guard dog, and `data/guard.log` had only one `WOOF!`.
  The guard dog writes its bark in `alerts.log`, and **then** the senses see the new mood "scared" and write
  "the mood changed" with the same reason (`guard dog: ...`). Two writers, one event.
- **The fix:** in `mood.sh`, `alert_if_changed` writes every mood change except "scared", because the guard dog
  already wrote that line (and it also writes the barks that come while BIMO is already scared).
- **How we tested:** opened port 4444: one line in `alerts.log`, one line on the page.
