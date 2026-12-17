# How to make BIMO show each mood (test plan)

Every member runs these tests **on their own laptop** and fills in their own results table at the end
(one commit each). Screenshots go in `evidence/screens/` named `<name>-<mood>.png`.

## 0. Start everything (4 Ubuntu windows)

Open Ubuntu 4 times (Windows key → type `Ubuntu` → Enter). In each window run `cd ~/syspet` first, then:

| Window | Command | What it is |
|---|---|---|
| 1 | `bash collector/collect.sh` | senses: prints one line every 5 s |
| 2 | `bash guard/guard.sh` | guard dog: checks every 10 s |
| 3 | `bash brain/brain.sh` | brain: one prediction every minute |
| 4 | `python3 -m http.server 8000` | serves the page |

Then open **http://localhost:8000/web/** in your browser. Keep it next to the Ubuntu windows.
To stop anything: click its window and press **Ctrl+C**.

Use a **5th Ubuntu window** (`cd ~/syspet`) for the test commands below.

## The 7 tests

### 1. happy `\(^o^)/` (green screen)
- **Do:** nothing. Just start everything and wait 10 seconds.
- **Why:** all numbers are below the limits in `syspet.conf`.
- **You should see:** "Ahlan! Everything is fine.", reason `everything is below the limits`.

### 2. tired `(~_~;)` (yellow screen) - CPU is busy
- **Do:** start one endless `yes` program per CPU core:
  ```bash
  for i in $(seq $(nproc)); do yes > /dev/null & done
  ```
- **Wait:** 5–10 seconds.
- **You should see:** CPU card near 100%, reason `CPU 99% >= 70%`.
- **Stop it:**
  ```bash
  pkill yes
  ```

### 3. feverish `(@~@)` (red screen) - too many processes
- **Do:** start 600 small sleeping processes:
  ```bash
  for i in $(seq 600); do sleep 300 & done
  ```
- **Wait:** 5–10 seconds.
- **You should see:** processes card above 500, reason `6xx processes >= 500`.
- **Stop it:**
  ```bash
  pkill -x sleep
  ```

### 4. hungry `(*Q*)` (orange screen) - disk almost full
Filling the real disk is dangerous, so we **move the limit** instead of filling the disk.
- **Do:** look at the "disk free" card (for example 19875 MB). Open the settings file:
  ```bash
  nano syspet.conf
  ```
  Change `DISK_HUNGRY_MB=5000` to a number **bigger** than your free space (for example `DISK_HUNGRY_MB=50000`).
  Save: **Ctrl+O**, **Enter**, **Ctrl+X**. Restart window 1 (Ctrl+C, then `bash collector/collect.sh`).
- **You should see:** reason `only 19875 MB free < 50000 MB`.
- **Put it back:** set `DISK_HUNGRY_MB=5000` again, save, restart window 1.
- **Don't commit** this change (`git checkout syspet.conf` undoes it).

### 5. scared `(;O;)!` (purple screen) - the guard dog barks (3 ways, try all)
BIMO stays scared for 60 seconds after each bark.
- **a. a new open port:**
  ```bash
  python3 -m http.server 4444
  ```
  wait ~10 s, then Ctrl+C. Reason: `guard dog: new open port 0.0.0.0:4444`.
- **b. a changed file:**
  ```bash
  echo "hacked" >> guard/watched/secret.txt
  ```
  Reason: `guard dog: file changed: watched/secret.txt`.
  Undo after the test: `git checkout guard/watched/secret.txt`
- **c. wrong passwords:**
  ```bash
  sudo -k; sudo ls
  ```
  type a **wrong** password 3 times. Reason: `guard dog: 3 failed login(s)`.

### 6. worried `(o_O;)` (blue screen) - the brain sees trouble coming
The brain needs **5 minutes** of data and looks for a number that is moving toward a limit.
Here we add 3 processes every 5 seconds (about 36 per minute), slowly, NOT all at once:
- **Do:**
  ```bash
  for i in $(seq 90); do sleep 1200 & sleep 1200 & sleep 1200 & sleep 5; done
  ```
  (this takes 7–8 minutes, leave it running)
- **Watch window 3:** after ~5–6 minutes it prints `worried|processes will reach 500 in about N min`.
- **You should see:** BIMO worried **before** reaching 500 processes, reason `brain: processes will reach 500 in about N min`.
- **Stop it:** press Ctrl+C, then
  ```bash
  pkill -x sleep
  ```
- **Note:** if your disk is below the hungry limit, BIMO shows hungry instead (hungry is more important than worried).

### 7. sleeping `(-.-)zZ` (pink screen) - nobody uses the computer
- **Do:** stop all tests and don't run anything in Ubuntu for **3 minutes** (your browser in Windows doesn't count).
- **You should see:** reason `CPU under 3% for 3 minutes`.
- **Wake it up:** run test 2 for 5 seconds.

## Where the proof is
- `data/alerts.log`: one line every time the mood changed (time | mood | reason)
  ```bash
  tail -20 data/alerts.log
  ```
- `data/history.csv`: every reading, every 5 seconds
- `data/brain.txt`: the brain's last prediction

## Results (each member adds their own table, in their own commit)

### Magdy's laptop (28 cores)
| Mood | Worked? | Time it took | Reason BIMO showed | Screenshot |
|---|---|---|---|---|
| happy | | | | |
| tired | | | | |
| feverish | | | | |
| hungry | | | | |
| scared | | | | |
| worried | | | | |
| sleeping | | | | |

### Lilly's laptop
(copy the table above)

### Rawan's laptop
(copy the table above)
