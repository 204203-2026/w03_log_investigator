# w03_log_investigator — Web Server Log Investigator

**Course:** 204203 Computer Science Technology
**Week:** 3
**Theme:** *"The server already wrote down everything. You just have to read it."*

> **Setup:** run `bash init.sh` before starting — it generates `access.log`.
> **Check anytime:** run `bash check.sh`
> **Submit:** run `bash submit.sh`

Everything you investigate lives in **`access.log`** at the lab root. Every
answer you save goes into the **`results/`** folder — so most commands end with
`> results/taskN.txt`.

---

## Agenda

This lab has **two tracks** — do them in order:

1. **Guided Walkthrough** (Sections 1–7) — one exact command per step, with the
   expected answer shown after it. Save each answer to `results/taskN.txt`.
2. **Challenge** (A–C) — scenarios with a goal but no scripted commands. You
   build the pipeline yourself, including your own `report.sh`.

---

## The data — `access.log`

Each line is one request in **Common Log Format**:

```
IP - - [timestamp] "METHOD /path HTTP/1.1" STATUS bytes
203.0.113.77 - - [13/Jul/2026:09:14:02 +0700] "GET /index.html HTTP/1.1" 200 2326
```

Reading it by whitespace field: `$1` is the IP, `$7` is the requested path,
and the number right before the byte count (`$9`) is the HTTP status.

Take a first look before you start:

```bash
head access.log
wc -l access.log
```

---

# Guided Walkthrough

## Section 1 — Total Requests

How many requests did the server handle? One line per request, so count lines:

```bash
wc -l < access.log > results/task1.txt
```

The `<` feeds the file *into* `wc` so the output is just the number, with no
filename attached. Expected: **2055**.

---

## Section 2 — How Many Were `GET`?

In Common Log Format the method sits right after the opening quote, as `"GET`.
Count only those lines:

```bash
grep -c '"GET' access.log > results/task2.txt
```

`grep -c` prints the *count* of matching lines instead of the lines themselves.
Expected: **2047** (everything except the handful of `POST` logins).

---

## Section 3 — How Many `404`s?

A `404` is "page not found." The status code stands alone between two spaces,
so match `" 404 "` — the spaces stop you from also matching a byte count that
happens to contain `404`:

```bash
grep -c ' 404 ' access.log > results/task3.txt
```

Expected: **72**. Something is generating a lot of missing-page traffic — you
will find out what in the Challenge.

---

## Section 4 — Who Visited? (Unique IPs, Sorted)

Pull the first field of every line, then collapse duplicates. `sort -u` sorts
and removes duplicates in one step:

```bash
awk '{ print $1 }' access.log | sort -u > results/task4.txt
```

`awk '{ print $1 }'` prints only the first whitespace field (the IP). Expected:
**9 unique IPs**, one per line, in sorted order.

---

## Section 5 — Top 3 Busiest IPs (the count idiom)

This is the pattern you will reuse constantly:

```bash
awk '{ print $1 }' access.log | sort | uniq -c | sort -rn | head -3 > results/task5.txt
```

Read it left to right: print each IP → `sort` so identical IPs sit together →
`uniq -c` collapses each run and prefixes its **count** → `sort -rn` sorts by
that number, highest first → `head -3` keeps the top three. Expected top line:

```
    800 203.0.113.77
```

> ⚠️ `uniq` only collapses **adjacent** duplicates — you must `sort` first, or
> the counts will be wrong.

---

## Section 6 — Most-Requested Page

Same idiom, but on the path field (`$7`) instead of the IP, and keep only the
single top result:

```bash
awk '{ print $7 }' access.log | sort | uniq -c | sort -rn | head -1 > results/task6.txt
```

Expected:

```
    800 /index.html
```

---

## Section 7 — Pull Every Error Line with a Regex

Every `4xx` and `5xx` response is an error. Match a status code that starts
with `4` or `5` followed by two more digits, surrounded by spaces:

```bash
grep -E ' [45][0-9][0-9] ' access.log > results/task7.txt
```

`grep -E` turns on extended regular expressions. `[45]` means "a 4 or a 5,"
and `[0-9]` matches any single digit — so `[45][0-9][0-9]` is any status from
400 to 599. Expected: **85 error lines** saved.

> ⚠️ The spaces around the pattern matter. Without them the regex could match
> three digits inside a byte count. And in a real path like `/style.css`, a
> literal dot must be written `\.` — a bare `.` in a regex matches *any*
> character.

---

# Challenge

No step-by-step commands here. You have the tools from Sections 1–7 — combine
them.

## Challenge A — Failed Logins

Someone is trying to log in and failing. A failed login is a `POST` to
`/login` that comes back `401`.

**Goal:** find how many failed login attempts there were and which IP(s) are
responsible. Save a count-per-IP breakdown to `results/challengeA.txt`.

*Hint:* filter for the login attempts first (`grep` the request, then `grep`
the `401`), pull the IP field, and finish with the count idiom from Section 5.
The grader expects the offending IP and the attempt count to both appear.

---

## Challenge B — Build `report.sh`

Turn your investigation into a reusable script. Write **`report.sh`** at the
lab root that:

- takes the log file as its first argument: `bash report.sh access.log`
- **validates** the file exists — if not, print a usage/error message and
  `exit 1`
- uses `$( ... )` command substitution with the pipelines you built above
- writes the whole block to **`report.txt`** with a **single** redirection
  (build the report, then redirect once — do **not** `>>` field by field
  inside a loop)
- prints a success line when done

`report.txt` must contain these five fields (label them clearly):

- total requests
- 404 count
- 500 count
- top IP
- most-requested page

Run it, then look at the result:

```bash
bash report.sh access.log
cat report.txt
```

> ⚠️ Read the filename from `$1` — do **not** hard-code `access.log` inside the
> script. The grader runs your `report.sh` against a **renamed** copy of the
> log, so a hard-coded name will produce the wrong numbers and fail.

---

## Challenge C — Stretch: Rank the 404 Pages

You saw 72 `404`s in Section 3. **Goal:** find out *which paths* they were —
rank the not-found paths from most to least common. Save the ranking to
`results/challengeC.txt`.

*Hint:* filter to just the `404` lines, pull the path field (`$7`), and apply
the count idiom. The busiest missing path should jump out — that is your
attacker's favourite door to knock on.

---

## Common Mistakes

**Forgot `\.` in a regex** — a bare `.` matches *any* character, so `index.html`
would also match `indexXhtml`. Escape the literal dot: `index\.html`.

**Hard-coded `access.log` in `report.sh`** — read `$1`. The grader renames the
log to catch this.

**Ran `uniq` without `sort` first** — `uniq` only collapses *adjacent* lines.
Always `sort | uniq -c`.

**Used `>` inside a loop** — `>` overwrites every time, so you keep only the
last line. Build the report as one string (or one command group) and redirect
**once** with a single `>`.
