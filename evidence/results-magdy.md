# Stress diary: magdy

- Date: 2026-12-18 18:21:59
- Computer: 28 CPU cores, 7.6 GB memory
- System: Ubuntu 26.04.1 LTS, kernel 6.18.58.1-microsoft-standard-WSL2
- Limits used: CPU_TIRED=70 %, PROCS_FEVER=500

| Mood wanted | What we did | BIMO showed | Worked? | Time | What BIMO saw | Reason on the page |
|---|---|---|---|---|---|---|
| tired | `yes` x 28 cores | tired | yes | 7 s | CPU 99 % | CPU 99% >= 70% |
| feverish | 600 x `sleep 300` | feverish | yes | 4 s | 647 processes | 647 processes >= 500 |
| scared | new port 4444 | scared | yes | 5 s | new open port 0.0.0.0:4444 | guard dog: new open port 0.0.0.0:4444 |

Hungry, worried and sleeping take minutes, so they are done by hand: see `evidence/test-plan.md`.
