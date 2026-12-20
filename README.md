# SysPet: BIMO

Operating Systems, Project 12. BIMO is a little handheld game console wearing a tarboosh.
Its face on the screen shows how our computer feels: happy, tired, hungry, feverish, scared, worried or sleeping.

![BIMO](web/bimo.svg)

## Team

| Member | Part | Folder | Branch |
|---|---|---|---|
| A: Magdy | The senses + the brain | `collector/`, `brain/` | `senses`, `brain` |
| B: Lilly Hazem | The guard dog | `guard/` | `guard-dog`, `guard-panel` |
| C: Rawan Hamada | The face & skeleton | `web/`, `start.sh`, README | `face`, `start` |

## What we use

Ubuntu (WSL on Windows), bash, awk, HTML/CSS/JavaScript, `python3 -m http.server`, Git + GitHub. No Docker.

## Run it

```bash
git clone https://github.com/MAGDY0-0-0/syspet.git ~/syspet
cd ~/syspet
bash start.sh        # starts the senses, the guard dog, the brain and the web server
```
Open **http://localhost:8000/web/**. The report of the last hour: **http://localhost:8000/web/report.html** or `bash report.sh`.

| Command | What it does |
|---|---|
| `bash stop.sh` | stops everything |
| `tail -f data/senses.log` | the senses print one line every 5 s (also `guard.log`, `brain.log`) |
| `bash tools/mood-test.sh <name>` | makes BIMO tired, feverish and scared, writes `evidence/results-<name>.md` |
| `nano syspet.conf` | every limit in one place (then `bash stop.sh; bash start.sh`) |

How to make every mood happen by hand: [`evidence/test-plan.md`](evidence/test-plan.md).

## How the parts talk

```
/proc, df, ss, auth.log
  senses (A)    ──► data/history.csv, data/state.json ──► brain (A) ──► data/brain.txt, data/last-hour.csv,
                                                                        data/memory.txt
  guard dog (B) ──► data/guard.txt, data/guard-ok.txt, data/alerts.log
  everything in data/ ──► web page (C): index.html, report.html
```

## Project layout

```
syspet/
├── syspet.conf        every limit and interval in one place
├── start.sh, stop.sh  start / stop everything (C)
├── report.sh          the last hour in the terminal (C)
├── collector/         senses: collect.sh (read every 5 s), mood.sh (decide the mood) (A)
├── brain/             brain.sh + predict.awk: a straight line over the last 30 min,
│                      memory.awk: the worst day of the week and BIMO's achievements (A)
├── guard/             guard.sh: ports, changed files, wrong passwords, CPU hogs (B)
├── web/               index.html, app.js, style.css, faces.js, bimo.js + bimo.css (BIMO's drawing
│                      and moves, and his tune when the mood changes), report.html (C),
│                      guard-panel.js (B), brain-bubble.js (A)
├── tools/             mood-test.sh: the quick stress test; limits.sh: how we chose the limits
├── data/              made at run time, not in Git
├── DESIGN.md          our 5 design choices and the limits from our data
├── AI_LOG.md          every use of AI tools
└── evidence/          test plan, stress diaries (results-*.md), bug stories, decision log
```

## Who drew which face

| Mood | Face | Drawn by |
|---|---|---|
| Happy | `(^_^)v` | Rawan |
| Worried | `(._.;)` | Rawan |
| Sleeping | `(u_u)zZ` | Rawan |
| Feverish | `(@~@)` | Lilly |
| Scared | `(;O;)!` | Lilly |
| Tired | `(~_~;)` | Magdy |
| Hungry | `(*Q*)` | Magdy |

## Plan

| # | Who | Step |
|---|---|---|
| 1 | C | repo, README, DESIGN.md, BIMO sketch |
| 2 | A | read the CPU % from `/proc/stat` |
| 3 | B | guard dog: spot new listening ports |
| 4 | A | memory, disk, load, processes into `history.csv` |
| 5 | C | page v1: live numbers |
| 6 | A | mood rules + `alerts.log` |
| 7 | C | page v2: BIMO's faces, animation, last 5 alerts |
| 8 | B | guard dog: changed files, failed logins, CPU hogs |
| 9 | A | brain: predict the next 30 minutes |
| 10 | C | `start.sh` + last-hour report |
| 11 | all | stress tests, limits from our data, bug stories, decision log |
| 12 | all | practise the discussion |
