# Bug 5: a port barked only once, ever (Lilly)

- **What happened:** in our automatic test (`tools/mood-test.sh`) we opened port 4444 again, but BIMO stayed
  happy for 40 seconds. The same test had worked the week before.
- **What we thought:** the guard dog was not running.
- **What it really was:** it was running. After every round we did
  `sort -u ports.now ports.seen -o ports.seen`, so `ports.seen` only **grew**: every port the dog ever saw
  stayed "normal" forever. Port 4444 was in the list from last week's test, so it never barked again.
  A real attacker who opens the same port twice would also be missed.
- **The fix:** compare with the **last round only**: after each round `mv ports.now ports.seen`.
  A port that closes and opens again barks again. On the first round after a start the dog only learns
  (ports opened while it was off are not "new").
- **How we tested:** ran `python3 -m http.server 4444` twice, with a break in between: two barks.
