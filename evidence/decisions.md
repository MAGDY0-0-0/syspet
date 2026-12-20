# Decision log

| # | Date | Decision | Why | Who |
|---|---|---|---|---|
| 1 | 2026-12-07 | No Docker: plain bash scripts + `python3 -m http.server` | The TA said Docker is not needed; one less thing to install on 3 laptops | all |
| 2 | 2026-12-07 | The pet is BIMO, a game console with a tarboosh | A face on a screen is easy to change with CSS; the tarboosh makes it ours | C |
| 3 | 2026-12-07 | On WSL the disk we watch is `/mnt/c` (the real C: drive) | WSL's own disk says ~1 TB free, which is not true | A |
| 4 | 2026-12-07 | "Feverish" = too many processes, not temperature | WSL has no temperature sensor (`/sys/class/thermal` has cooling devices but no `thermal_zone`) | A |
| 5 | 2026-12-07 | The scripts talk through small files in `data/` | Each part can be started, stopped and tested alone; the page only reads files | all |
| 6 | 2026-12-07 | The guard dog skips ports on 127.x | Only our own computer can reach them, and Docker/containerd opened random ones there | B |
| 7 | 2026-12-07 | A program needs 18 rounds (3 min) above 80 % CPU before it is a "hog" | A compile or an update is busy for a short time; we only want long ones | B |
| 8 | 2026-12-07 | BIMO stays scared for 60 s after a bark | A bark lasts one moment; 60 s gives us time to see it on the page | A, B |
| 9 | 2026-12-17 | The brain draws a straight line (least squares) over the last 30 min | Simple to explain and to compute in awk; enough to see "going up" or "going down" | A |
| 10 | 2026-12-17 | Worried comes after tired and before sleeping | A problem that is here now matters more than one that may come | A |
| 11 | 2026-12-17 | The brain needs 5 minutes of data before it predicts | With 1-2 minutes, one spike makes a steep line and a false "worried" | A |
| 12 | 2026-12-18 | Every part writes `.tmp` then `mv` | `mv` is one step, so the page never reads a half-written file (bug 4) | A |
| 13 | 2026-12-18 | start.sh uses `setsid`, stop.sh kills the process group | Killing only the script let it run one more round (bug 3) | C |
| 14 | 2026-12-18 | The guard panel and the brain bubble are separate JS files the page loads | Lilly and Magdy can add them without editing Rawan's files (no merge conflicts) | all |
| 15 | 2026-12-18 | BIMO speaks Arabic too, and its buttons blink when the network passes 100 KB/s | Personality from DESIGN.md C | C, A |
| 16 | 2026-12-18 | start.sh starts the web server first and the guard dog last | The dog learns the "normal" ports in its first round; port 8000 must be open by then (bug 8) | C |
| 17 | 2026-12-18 | New look: a dark "room" with ring gauges, taken from a design kit | It was clearer than our light page. We kept our 7 moods (the kit had 4), the tarboosh (the kit had an antenna), and removed its buttons and menus that did nothing | all |
| 18 | 2026-12-18 | The page reads the limits from `syspet.conf` | One place for every limit: change it once and the scripts and the page agree | C |
| 19 | 2026-12-20 | A CPU hog is a program busy **now** (CPU seconds used between two rounds), for 18 rounds **in a row** | `ps %cpu` is the average over the program's whole life, and the old strikes never went back to 0 (bug 11) | B |
| 20 | 2026-12-20 | With no `/var/log/auth.log` the "Logins" tick is grey, not green | A check that cannot run must not look like "no failed logins" | B |
| 21 | 2026-12-20 | The brain makes no prediction when the newest reading is more than 60 s old | Old lines are not "now" (bug 9) | A |
| 22 | 2026-12-20 | BIMO's memory looks at the last 7 days, and counts only the time BIMO was on | "A day without fever" must mean a day we really watched | A |
| 23 | 2026-12-20 | The sound is off until you press "Sound on" | Browsers block sound before a click, and nobody wants a beeping page by surprise | C |
