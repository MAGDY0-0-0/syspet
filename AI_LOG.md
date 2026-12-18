# AI log

Every time we used an AI tool. Our TA allowed AI; we still tested everything on our own laptops
and we must be able to explain every line.

| Date | Who | Tool | What we asked | What we kept | What we changed / decided ourselves |
|---|---|---|---|---|---|
| 2026-12-07 | C | Claude | Repo skeleton, README, design choices, BIMO sketch | All | Picked the tarboosh and the name BIMO |
| 2026-12-07 | A | Claude | How to read CPU % from `/proc/stat` in bash | The two-readings idea | Watch `/mnt/c` instead of `/` on WSL (WSL's own disk says 1 TB) |
| 2026-12-07 | A | Claude | Mood rules and their order | Order scared > feverish > hungry > tired | "Feverish" = processes, because WSL has no temperature sensor |
| 2026-12-07 | B | Claude | Guard dog: ports, changed files, failed logins, CPU hogs | The 4 checks | Skip 127.x ports; 18 rounds before a CPU hog barks |
| 2026-12-07 | C | Claude | Page with BIMO's faces and animation | SVG + CSS moods | Each of us drew our own ASCII faces |
| 2026-12-17 | A | Claude | Predict the next 30 minutes in awk | Straight line (least squares) | Needs 5 min of data; worried comes after tired |
| 2026-12-18 | C | Claude | start.sh / stop.sh / last-hour report | All, after fixing bug 3 | Arabic lines for BIMO |
| 2026-12-18 | B | Claude | Guard panel on the page; why port 4444 stopped barking | All | Compare ports with the last round only (bug 5) |
| 2026-12-18 | A | Claude | Thought bubble for the brain; false "worried" after a spike | All | The "agree with the last minute" check (bug 6) |
| 2026-12-18 | all | Claude | Test plan and `tools/mood-test.sh` | All | Ran it on our own laptops; the results files are ours |
| 2026-12-18 | C | AI design tool + Claude | A better look for the page (a design kit), then fit it to our project | The dark room, ring gauges, BIMO's body | 7 moods not 4, our tarboosh, real numbers only, removed the controls that did nothing, better phrases |
