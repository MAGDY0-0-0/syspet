# Bug 1: the guard dog never barked at a new port (Lilly)

- **What happened:** we opened a new port with `python3 -m http.server 4444`, but BIMO did not get scared.
- **What we thought:** maybe `ss` does not show python's port, or 10 seconds is too short.
- **What it really was:** `ss -Htln` showed the port fine. On the very first round the file `data/guard/ports.seen`
  did not exist yet, so `sort -u ports.now ports.seen -o ports.seen` failed. The dog never remembered any port,
  so `comm` had nothing to compare with.
- **The fix:** on the first round we copy `ports.now` to `ports.seen` ("this is normal"), and only from the second
  round we compare with `comm -13` (commit d1ee649).
- **How we tested:** started the guard, waited 10 s, ran `python3 -m http.server 4444`: within 10 s the alert
  `guard dog: new open port 0.0.0.0:4444` appeared and BIMO turned scared.
