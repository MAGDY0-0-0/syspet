# Bug 12: deleting a watched file made no bark (Lilly)

- **Found by:** the second review of the project (an AI reviewer, see `AI_LOG.md`), then tested by us.
- **What happened:** `rm guard/watched/secret.txt` and nothing happened: no bark, BIMO stayed calm.
  Deleting a file is as suspicious as changing it (an attacker can delete a log to hide).
- **What it really was:** `check_files` only looked at the files that are there **now** and asked
  "did I see it before, with the same fingerprint?". A deleted file is not in "now", so nobody asked about it.
- **The fix:** awk also remembers every name of this round (`now[$2] = 1`), and at the `END` it goes through
  the last round's names: a name that is not in `now` anymore = `file removed: <name>`.
- **How we tested:** made `guard/watched/test-remove.txt` (bark: `new file`), then deleted it:
  `00:07:42 | scared | guard dog: file removed: watched/test-remove.txt`.
