# Our design choices

## A. Log format
`data/history.csv`, CSV with a header line, one line every 5 seconds:
`time,epoch,cpu,mem,disk_free_mb,load1,procs,mood`
`data/state.json` holds only the newest reading for the page, plus `net_kbs`, the reason for the mood,
and the size of the machine (cores, total memory, disk size) so the gauges can show "3.2 of 7.6 GB".

## B. Thresholds (from our own data)
Measured on Magdy's laptop (28 cores, WSL Ubuntu): 10,140 calm readings (happy or sleeping) between
7 and 17 December, before the stress tests, plus the stress tests themselves (`evidence/results-*.md`).
Anyone can print these numbers again from `data/history.csv`:  `bash tools/limits.sh 2026-12-17`

| Limit in `syspet.conf` | Normal use (calm readings) | Under stress | Why this number |
|---|---|---|---|
| `CPU_TIRED=70` | median 0 %, 99 % of readings 0 %, highest 63 % | `yes` on every core: 99 % in 7 s | above everything normal, far below a real overload |
| `LOAD_TIRED=4` | 99 % of readings under 0.68, highest 3.80 | | the highest normal load was 3.80 |
| `PROCS_FEVER=500` | median 33, 99 % under 38, highest 151 | 600 x `sleep`: 632-647 | 3x the highest normal, under the test |
| `DISK_HUNGRY_MB=5000` | free space went from 23.4 GB down to 2.6 GB | on 17 Dec C: really fell to 2.6 GB and BIMO was hungry | under 5 GB Windows updates start to fail |
| `SLEEP_CPU=3`, `SLEEP_MINUTES=3` | WSL is idle most of the time | | 3 minutes of nothing = nobody is using it |
| `BRAIN_WINDOW=30`, `BRAIN_AHEAD=30` | | +36 processes/min -> worried 7 min before 500 | half an hour back to predict half an hour ahead |

Note: `/proc/stat` inside WSL measures the Linux side only, not Windows. That is why the CPU is 0 % most of the time.

## C. Personality
BIMO: a purple handheld game console with a screen, a D-pad, two buttons and a red tarboosh with a gold tassel.
It lives in a dark "room": BIMO in the middle, 3 gauges on each side, the last hour, the guard dog and what happened below.
Every mood has its own face and movement (happy waves, tired pants, hungry drools, feverish steams, scared puts its hands up
and its tarboosh jumps, worried looks left and right, sleeping breathes slowly and its tarboosh slips).
It talks short and cheerful, in English and Egyptian Arabic, and jumps when you poke it.
Habit: its two buttons blink when the network moves more than 100 KB/s (`net_kbs` from `/proc/net/dev`).

## D. Extra metric
Number of processes (WSL has no temperature sensor): too many processes = feverish.

## E. Report style
The average, min and max of every number for the last hour, one CPU + memory chart, the time spent in each mood
and the mood changes:
`bash report.sh` in the terminal, or `web/report.html` in the browser (it can be printed to PDF).
