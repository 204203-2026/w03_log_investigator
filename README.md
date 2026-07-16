# w03_log_investigator — Web Server Log Investigator

**Course:** 204203 Computer Science Technology
**Week:** 3
**Theme:** *"The server already wrote down everything. You just have to read it."*

---

## What You Will Learn

Direct payoff of the Week 3 lecture on text processing: you point `grep`,
**regular expressions**, `awk`, and the count idiom at a real web-server log and
answer real questions — then package it into your first `report.sh`.

| Section | Skills |
|---------|--------|
| 1 — Total requests | `wc -l`, input redirection `<` |
| 2 — Count `GET` | `grep -c` |
| 3 — Count `404` | matching a status code with spaces |
| 4 — Unique IPs | `awk '{print $1}'`, `sort -u` |
| 5 — Top 3 IPs | the count idiom: `sort \| uniq -c \| sort -rn` |
| 6 — Top page | `awk '{print $7}'` + count idiom |
| 7 — Error lines | `grep -E ' [45][0-9][0-9] '` |
| Challenge | failed-login hunt, `report.sh`, ranking 404 paths |

---

## Getting Started

You can do this lab two ways: entirely in the browser with a **GitHub
Codespace**, or on **your VM** from `w00_setup` over SSH. Pick one track below —
Step 3 onward is identical either way.

| | Codespace | VM |
|---|---|---|
| Where the terminal runs | Browser | Your VM (`10.110.x.x`), connected from the lab machine |
| How you get the code | Click **Use this template** on GitHub | `git clone` by hand |
| Setup time | ~1 minute | ~2 minutes |
| Requires | Nothing extra | `w00_setup` already completed (SSH key, `gh auth login`, git identity) |

> ⚠️ **Two machines, if you use the VM track:** the lab machine is shared and
> stores nothing. Your VM is where your SSH key, `gh` login, and code live. You
> connect lab machine → VM with a password every session, same as `w00_setup`.

---

### Track A — GitHub Codespace

#### A1 — Create Your Repo from the Template

This repository is a **template** inside the **204203-2026** organization.
You must create your own copy — do not work directly in the template.

1. Make sure you are logged into GitHub and have joined **204203-2026**
   *(you did this in w00_setup — if not, ask your instructor)*
2. Click the green **Use this template** button at the top of this page
3. Click **Create a new repository**
4. Under **Owner** — select **204203-2026** (not your personal account)
5. Set the repository name to `w03_log_investigator-STUDENTID`
   Replace `STUDENTID` with your 9-digit student ID
   Example: `w03_log_investigator-640123456`
6. Set visibility to **Private**
7. Click **Create repository**

> ⚠️ Owner must be **204203-2026**, not your personal account.
> Wrong owner = instructor cannot see your submission = no grade.

---

#### A2 — Open in GitHub Codespace

1. Go to your newly created repo
2. Click the green **Code** button → **Codespaces** tab → **Create codespace on main**
3. Wait 30–60 seconds for the environment to load

A full Ubuntu Linux terminal opens in your browser — no installation needed.

> 💡 If you do not see the terminal: **View → Terminal** or press `` Ctrl+` ``

Skip to **Step 3 — Set Up the Lab Environment** below.

---

### Track B — Your VM

Do this from the lab machine, connected to your VM — the same setup as
`w00_setup`.

#### B1 — Connect to Your VM

```bash
ssh user6805xxxxx@10.110.x.x
```

Replace `user6805xxxxx` and `10.110.x.x` with your own username and VM IP.
Confirm your prompt reads `user6805xxxxx@user6805xxxxx:~$`.

#### B2 — Clone the Template

```bash
gh auth status                       # confirm: Git operations protocol: https
git clone https://github.com/204203-2026/w03_log_investigator.git w03_log_investigator-6805xxxxx
cd w03_log_investigator-6805xxxxx
```

#### B3 — Detach from the Template's Git History

```bash
rm -rf .git
git init
git branch -M main
```

#### B4 — Create Your Own Repository on GitHub

```bash
gh repo view 204203-2026/w03_log_investigator-6805xxxxx   # exists? go to B5
gh repo create 204203-2026/w03_log_investigator-6805xxxxx --private
```

> ⚠️ Owner must be **204203-2026**. Do not add a README, `.gitignore`, or
> license — this local folder already has everything.

#### B5 — Add the Remote and Push

```bash
git remote add origin https://github.com/204203-2026/w03_log_investigator-6805xxxxx.git
git remote -v                                 # confirm origin is YOUR repo
gh auth refresh -h github.com -s workflow      # needed to push the workflow file
git add .
git commit -m "Start w03_log_investigator"
git push -u origin main
```

---

### Step 3 — Set Up the Lab Environment

Run this once:

```bash
bash init.sh
```

This generates **`access.log`** (the web-server log you will investigate) and
the **`results/`** folder where your answers go.

> 💡 `access.log` is regenerated deterministically — everyone gets the exact
> same log, so the autograder knows the correct answers in advance.

---

### Step 4 — Follow the Lab Tasks

Open `TASKS.md` and work through the **Guided Walkthrough** (Sections 1–7),
then the **Challenge** (A–C). Each guided step shows the exact command and the
expected answer.

---

### Step 5 — Check Your Work

```bash
bash check.sh
```

Run it as many times as you want. It shows PASS or FAIL per task and writes
`report.json` with your score.

---

### Step 6 — Submit

```bash
bash submit.sh
```

This validates your results, commits, and pushes to GitHub. GitHub Actions then
runs automatically — check the **Actions tab** in your repo.

---

## File Structure

```
w03_log_investigator/
├── README.md         ← you are here
├── TASKS.md          ← lab instructions (follow this)
├── init.sh           ← run once to generate access.log + results/
├── check.sh          ← run anytime to check your answers (writes report.json)
├── submit.sh         ← run when ready to submit
├── about_me.txt      ← fill in your details
├── access.log        ← created by init.sh — the log you investigate (not committed)
├── report.sh         ← YOU create this in Challenge B
├── report.txt        ← produced by your report.sh
└── results/          ← your answers go here — created by init.sh
    ├── task1.txt … task7.txt
    ├── challengeA.txt, challengeC.txt
    └── report.json   ← written by check.sh — do not edit manually
```

`access.log` is **not committed** (it is regenerated by `init.sh`). Your
`results/`, `report.sh`, and `report.txt` are what get graded and pushed.

---

## Task Summary

| Task | Section | Command(s) Used | Save to |
|------|---------|-----------------|---------|
| 1 | 1 | `wc -l <` | `results/task1.txt` |
| 2 | 2 | `grep -c '"GET'` | `results/task2.txt` |
| 3 | 3 | `grep -c ' 404 '` | `results/task3.txt` |
| 4 | 4 | `awk '{print $1}' \| sort -u` | `results/task4.txt` |
| 5 | 5 | count idiom on `$1` | `results/task5.txt` |
| 6 | 6 | count idiom on `$7` | `results/task6.txt` |
| 7 | 7 | `grep -E ' [45][0-9][0-9] '` | `results/task7.txt` |
| Challenge A | A | failed-login hunt | `results/challengeA.txt` |
| Challenge B | B | build `report.sh` | `report.sh` + `report.txt` |
| Challenge C | C | rank 404 paths | `results/challengeC.txt` |

---

## Grading

`check.sh` runs on your machine, re-derives the correct answers from
`access.log`, compares them against what you saved, and writes
`results/report.json`. For Challenge B it runs your `report.sh` against a
**renamed** copy of the log — a hard-coded `access.log` will fail this.

`submit.sh` pushes your work to GitHub, where the **Autograding** workflow
re-runs the same checks on `ubuntu-latest`. Your score in the Actions tab is the
official grade.

---

## Getting Help

```bash
head access.log          # look at the first lines
man grep                 # what do -c, -E, -o do?
```

If `check.sh` says FAIL, read the message — it tells you the expected answer and
the exact command to reproduce it.
