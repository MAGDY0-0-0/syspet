# Bug 11: the CPU hog check did not count "3 minutes in a row" (Lilly)

- **Found by:** the second review of the project (an AI reviewer, see `AI_LOG.md`), then tested by us.
- **What happened (2 problems):**
  1. A program got a strike in every round it was busy, but **a calm round never took the strikes away**.
     Busy 1 minute, calm 10 minutes, busy 2 minutes = 18 strikes = a bark, although it was never busy
     for 3 minutes in a row.
  2. `ps %cpu` is **not** "how busy is it now". It is the CPU time divided by the program's whole life.
     A program that slept for 10 hours and just started using 100 % shows about 1 %, so it could hide.
- **The fix:**
  1. Every round we keep the strikes only of the programs that are busy **this** round. One calm round = 0.
  2. `ps -eo pid,times,comm` gives the CPU **seconds** each program used since it started. We save it every
     round (`cpu.seen`); (seconds now − seconds last round) × 100 ÷ seconds between the rounds = % busy now.
     This is the same idea as the CPU % of the senses (two readings of `/proc/stat`).
- **How we tested:** two `yes > /dev/null` programs, A and B, not in `allowlist.txt`.
  A ran all the time; B was paused for 20 s after 90 s (`kill -STOP`, then `kill -CONT`).
  A barked after 200 s: `unknown program 'yes' (pid 229815) used 100% CPU for 3 minutes`.
  B's strikes went back to 0 during the pause, so B barked only at 300 s: 3 minutes after it went on again.
  Before the fix B would have barked together with A (its strikes never went back to 0), although at that
  moment it had not been busy for 3 minutes in a row.
