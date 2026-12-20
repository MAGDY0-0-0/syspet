# SysPet: BIMO

Operating Systems, Project 12. BIMO is a little handheld game console wearing a tarboosh.
Its face on the screen shows how our computer feels: happy, tired, hungry, feverish, scared, worried or sleeping.

![BIMO](web/bimo.svg)

## Team

| Member | Part | Folder | Branch |
|---|---|---|---|
| A: Magdy | The senses + the brain | `collector/`, `brain/` | `senses`, `brain` |
| B: Lilly Hazem | The guard dog | `guard/` | `guard-dog` |
| C: Rawan Hamada | The face & skeleton | `web/`, `start.sh`, README | `face` |

## What we use

Ubuntu (WSL on Windows), bash, awk, HTML/CSS/JavaScript, `python3 -m http.server`, Git + GitHub. No Docker.

## How the parts talk

```
/proc, df, ss, auth.log
  senses (A)    ──► data/history.csv, data/state.json ──► brain (A) ──► data/brain.txt
  guard dog (B) ──► data/guard.txt, data/alerts.log
  everything in data/ ──► web page (C)
```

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
