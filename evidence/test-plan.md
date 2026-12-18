# How to make BIMO show each mood (test plan)

Every member runs these tests **on their own laptop** and commits their own results file
(`evidence/results-<name>.md`). Screenshots go in `evidence/screens/`.

## 0. Start everything

```bash
cd ~/syspet
bash start.sh
```
Open **http://localhost:8000/web/** in your browser and keep it next to Ubuntu.
Run the test commands below in the same Ubuntu window. `bash stop.sh` stops everything.

(Without start.sh: open 4 Ubuntu windows and run `bash collector/collect.sh`, `bash guard/guard.sh`,
`bash brain/brain.sh` and `python3 -m http.server 8000`, one in each.)

## The quick way: 3 moods in 2 minutes

```bash
bash tools/mood-test.sh <your-name>
```
It makes BIMO tired, feverish and scared on your laptop and writes `evidence/results-<your-name>.md`
with your laptop's numbers. The other 4 moods take minutes, so do them by hand (below).

## The 7 tests by hand

### 1. happy (green screen)
- **Do:** nothing. Just start everything and wait 10 seconds.
- **Why:** all numbers are below the limits in `syspet.conf`.
- **You should see:** "Ahlan! Everything is fine.", reason `everything is below the limits`.

### 2. tired (yellow screen) - the CPU is busy
- **Do:** start one endless `yes` program per CPU core:
  ```bash
  for i in $(seq $(nproc)); do yes > /dev/null & done
  ```
- **Wait:** 5–10 seconds.
- **You should see:** CPU card near 100 %, reason `CPU 99% >= 70%`.
- **Stop it:** `pkill yes`

### 3. feverish (red screen) - too many processes
- **Do:** start 600 small sleeping processes:
  ```bash
  for i in $(seq 600); do sleep 300 & done
  ```
- **Wait:** 5–10 seconds.
- **You should see:** processes card above 500, reason `6xx processes >= 500`.
- **Stop it:** `pkill -x sleep`

### 4. hungry (orange screen) - the disk is almost full
Filling the real disk is dangerous, so we **move the limit** instead of filling the disk.
- **Do:** look at the "Free disk" card (for example 34.7 GB = about 35500 MB), then:
  ```bash
  sed -i 's/^DISK_HUNGRY_MB=5000/DISK_HUNGRY_MB=500000/' syspet.conf
  bash stop.sh; bash start.sh
  ```
- **You should see:** reason `only 35500 MB free < 500000 MB`.
- **Put it back:**
  ```bash
  git checkout syspet.conf
  bash stop.sh; bash start.sh
  ```

### 5. scared (purple screen) - the guard dog barks (3 ways)
BIMO stays scared for 60 seconds after each bark, and the dog on the page shakes.
- **a. a new open port:** `python3 -m http.server 4444`, wait ~10 s, then Ctrl+C.
  Reason: `guard dog: new open port 0.0.0.0:4444`.
- **b. a changed file:** `echo "hacked" >> guard/watched/secret.txt`
  Reason: `guard dog: file changed: watched/secret.txt`. Undo: `git checkout guard/watched/secret.txt`
- **c. wrong passwords:** `sudo -k; sudo ls` and type a **wrong** password 3 times.
  Reason: `guard dog: 3 failed login(s)`.

### 6. worried (blue screen) - the brain sees trouble coming
The brain needs **5 minutes** of data and looks for a number moving toward a limit.
Here we add 3 processes every 5 seconds (about 36 per minute), slowly, not all at once:
- **Do:**
  ```bash
  for i in $(seq 90); do sleep 1500 & sleep 1500 & sleep 1500 & sleep 5; done
  ```
  (this takes 7–8 minutes, leave it running)
- **You should see:** after 5–6 minutes the thought bubble over BIMO says
  `processes will reach 500 in about N min` and BIMO is worried **before** reaching 500.
- **Stop it:** Ctrl+C, then `pkill -x sleep`
- **Note:** if your disk is below the hungry limit, BIMO shows hungry instead (hungry is more important).

### 7. sleeping (pink screen) - nobody uses the computer
- **Do:** stop all tests and don't run anything in Ubuntu for **3 minutes** (the browser in Windows doesn't count).
- **You should see:** reason `CPU under 3% for 3 minutes`.

## Where the proof is
- `data/alerts.log`: one line every time the mood changed: `tail -n 20 data/alerts.log`
- `data/history.csv`: every reading, every 5 seconds
- `data/brain.txt`: the brain's last prediction
- `bash report.sh`: the last hour in numbers
