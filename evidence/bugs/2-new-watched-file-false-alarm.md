# Bug 2: a false alarm when we added /etc/group to the watch list (Lilly)

- **What happened:** right after we added `/etc/group` to `check_files`, the dog barked
  `file changed: /etc/group` on its first round, and BIMO was scared for nothing.
- **What we thought:** someone (or apt) changed `/etc/group`.
- **What it really was:** nobody changed it. `comm -13 files.seen files.now` prints every line that is new,
  and the `/etc/group` line was new only because the file was not in the list before.
  So "a file we just started watching" looked the same as "a file that changed".
- **The fix:** compare by file name with awk: same name + different fingerprint = **changed**.
  A name we never saw is only reported as **new file** when it is inside `guard/watched/`.
- **How we tested:** removed the `/etc/group` line from `data/guard/files.seen` (like an old laptop) and started
  the guard: no bark. Then `echo hacked >> guard/watched/secret.txt` -> `file changed: watched/secret.txt`, and
  `echo x > guard/watched/new.txt` -> `new file: watched/new.txt`.
