# Team tasks for today (Lilly and Rawan)

The TA checks **who** made each commit and each review, so do these steps on **your own laptop** with **your own GitHub account**.
If you see an error, copy it and send it to Magdy.

## Both of you, once

1. Accept the invitation: open https://github.com/MAGDY0-0-0/syspet/invitations and click **Accept**.
2. Open a terminal (Ubuntu is best; Git Bash on Windows is fine for today).
3. Install the GitHub tool and sign in:
   ```bash
   sudo apt update && sudo apt install -y git gh     # Ubuntu only (Git Bash: install gh from https://cli.github.com)
   gh auth login                                      # GitHub.com -> HTTPS -> Login with a web browser
   gh auth setup-git
   ```
4. Tell Git who you are (the email of YOUR GitHub account):
   ```bash
   git config --global user.name "Your Name"
   git config --global user.email "your-github-email"
   ```
5. Get the project:
   ```bash
   git clone https://github.com/MAGDY0-0-0/syspet.git
   cd syspet
   ```

## Lilly (B): guard dog

```bash
git checkout guard-dog
git pull
```

**Commit 1: your bug story.** Create `evidence/bug-stories.md` (`nano evidence/bug-stories.md`) and write in your own words:
```
## Bug 1: the port check never barked (Lilly)
- What happened: we opened port 4444 but the guard dog stayed quiet.
- What we thought: ...
- What it really was: on the first round ports.seen did not exist, so sort failed and nothing was remembered.
- The fix: on the first round we copy ports.now to ports.seen (commit d1ee649).
```
```bash
git add evidence/bug-stories.md
git commit -m "guard dog: bug story about the port check"
```

**Commit 2: watch one more file.** In `guard/guard.sh`, inside `check_files`, change
`sha256sum /etc/passwd /etc/hosts watched/*` to `sha256sum /etc/passwd /etc/hosts /etc/group watched/*`
```bash
git add guard/guard.sh
git commit -m "guard dog: also watch /etc/group"
git push
gh pr create --base main --head guard-dog --title "Guard dog: 4 checks" --body "Ports, changed files, failed logins, CPU hogs. BIMO gets scared when the dog barks."
```

## Rawan (C): page

```bash
git checkout face
git pull
```

**Commit 1: your faces.** In `web/faces.js`, change the `face:` text of **happy**, **worried** and **sleeping** to your own ASCII drawings (keyboard characters only, keep the quotes).
```bash
git add web/faces.js
git commit -m "face: Rawan draws the happy, worried and sleeping faces"
```

**Commit 2: who drew which face.** Add this at the end of `README.md` with your faces:
```
## Who drew which face
| Mood | Face | Drawn by |
|---|---|---|
| Happy | ... | Rawan |
| Worried | ... | Rawan |
| Sleeping | ... | Rawan |
| Scared, Feverish | ... | Lilly |
| Tired, Hungry | ... | Magdy |
```
```bash
git add README.md
git commit -m "README: who drew which face"
git push
gh pr create --base main --head face --title "BIMO page" --body "Live numbers, BIMO's faces and animation, last 5 alerts."
```

## Reviews (the rubric: merged through a pull request that ANOTHER member reviews)

| Pull request | Reviewed and merged by |
|---|---|
| Lilly's `guard-dog` | Rawan |
| Rawan's `face` | Lilly |
| Magdy's `senses` | Lilly or Rawan |

On GitHub: open the pull request -> **Files changed** -> **Review changes** -> write one real comment -> **Approve** -> **Merge**.
