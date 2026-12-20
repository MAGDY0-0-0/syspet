# Bug 8: after every start, the guard dog barked at our own web server (Rawan)

- **What happened:** every time we ran `bash start.sh`, BIMO was scared 10 seconds later:
  `guard dog: new open port 0.0.0.0:8000`.
- **What we thought:** port 8000 was left open by the last run.
- **What it really was:** start.sh started the parts in this order: senses, guard dog, brain, **web server last**.
  The guard dog's first round learns which ports are "normal", and at that moment port 8000 was not open yet.
  One round later the web server was listening, so for the dog it was a new port.
- **The fix:** start.sh starts the web server **first**, waits 1 second, and starts the guard dog **last**,
  so port 8000 is already open when the dog learns what is normal.
- **How we tested:** `bash stop.sh; bash start.sh`, waited 30 s: no bark. Then `python3 -m http.server 4444`
  still barks, so the dog still works.
