#!/usr/bin/env bash
# =============================================================
# w03_log_investigator — check.sh
# Self-check. Run on your own machine anytime.
# Re-derives the correct answers from access.log, compares them
# to what you saved, and writes results/report.json.
# =============================================================
# Course conventions (do not change):
#   • No `set -e` — this script handles its own errors.
#   • Arithmetic uses  counter=$((counter + 1))  (never ((counter++))).
#   • Always exits 0 — pass/fail is encoded in report.json.
#   • Repo root is located with `git rev-parse --show-toplevel`.

ROOT=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
cd "$ROOT" || exit 0

LOG="access.log"
RESULTS="results"
JSON="$RESULTS/report.json"

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

PASS=0
FAIL=0
JSON_ITEMS=""

mkdir -p "$RESULTS"

echo "=============================================="
echo "  w03_log_investigator — Self Check"
echo "=============================================="

# ── Guard: the log must exist ────────────────────────────────
if [ ! -f "$LOG" ]; then
  echo -e "${RED}❌ $LOG not found. Run: bash init.sh${NC}"
  printf '{\n  "score": 0,\n  "total": 10,\n  "results": []\n}\n' > "$JSON"
  echo "📄 Wrote $JSON"
  exit 0
fi

# ── Helpers ──────────────────────────────────────────────────
trim() { tr -d '[:space:]'; }
squeeze() { sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]\{1,\}/ /g' -e 's/[[:space:]]*$//'; }

record() { # record <name> <PASS|FAIL> <message>
  local name=$1 status=$2 msg=$3
  if [ "$status" = "PASS" ]; then
    echo -e "${GREEN}✅ $name PASS${NC} — $msg"
    PASS=$((PASS + 1))
    JSON_ITEMS="$JSON_ITEMS{\"name\": \"$name\", \"status\": \"pass\"},"
  else
    echo -e "${RED}❌ $name FAIL${NC} — $msg"
    FAIL=$((FAIL + 1))
    JSON_ITEMS="$JSON_ITEMS{\"name\": \"$name\", \"status\": \"fail\"},"
  fi
}

section() { echo ""; echo -e "${CYAN}── $1 ──${NC}"; }

saved() { tr -d '\r' < "$RESULTS/$1" 2>/dev/null; }

# ── Expected answers, re-derived from the log ────────────────
exp_total=$(wc -l < "$LOG" | trim)
exp_get=$(grep -c '"GET' "$LOG" | trim)
exp_404=$(grep -c ' 404 ' "$LOG" | trim)
exp_500=$(grep -c ' 500 ' "$LOG" | trim)
exp_uniq_ips=$(awk '{ print $1 }' "$LOG" | sort -u)
exp_top3=$(awk '{ print $1 }' "$LOG" | sort | uniq -c | sort -rn | head -3)
exp_toppage=$(awk '{ print $7 }' "$LOG" | sort | uniq -c | sort -rn | head -1)
exp_errors=$(grep -E ' [45][0-9][0-9] ' "$LOG")
exp_errcount=$(printf '%s\n' "$exp_errors" | grep -c '')
exp_topip=$(awk '{ print $1 }' "$LOG" | sort | uniq -c | sort -rn | head -1 | awk '{ print $2 }')

# ════════════════════════════════════════════════════════════
section "Guided Walkthrough"

# Task 1 — total requests
if [ -f "$RESULTS/task1.txt" ] && [ "$(saved task1.txt | trim)" = "$exp_total" ]; then
  record "task1" "PASS" "total requests = $exp_total"
else
  record "task1" "FAIL" "expected $exp_total — run: wc -l < access.log > results/task1.txt"
fi

# Task 2 — GET count
if [ -f "$RESULTS/task2.txt" ] && [ "$(saved task2.txt | trim)" = "$exp_get" ]; then
  record "task2" "PASS" "GET requests = $exp_get"
else
  record "task2" "FAIL" "expected $exp_get — run: grep -c '\"GET' access.log > results/task2.txt"
fi

# Task 3 — 404 count
if [ -f "$RESULTS/task3.txt" ] && [ "$(saved task3.txt | trim)" = "$exp_404" ]; then
  record "task3" "PASS" "404 responses = $exp_404"
else
  record "task3" "FAIL" "expected $exp_404 — run: grep -c ' 404 ' access.log > results/task3.txt"
fi

# Task 4 — unique IPs, sorted
if [ -f "$RESULTS/task4.txt" ] && [ "$(saved task4.txt | squeeze | sed '/^$/d')" = "$(printf '%s\n' "$exp_uniq_ips" | squeeze)" ]; then
  n=$(printf '%s\n' "$exp_uniq_ips" | grep -c '')
  record "task4" "PASS" "$n unique IPs, sorted"
else
  record "task4" "FAIL" "list must match: awk '{print \$1}' access.log | sort -u"
fi

# Task 5 — top 3 IPs
if [ -f "$RESULTS/task5.txt" ] && [ "$(saved task5.txt | squeeze | sed '/^$/d')" = "$(printf '%s\n' "$exp_top3" | squeeze)" ]; then
  record "task5" "PASS" "top 3 IPs correct (busiest: $exp_topip)"
else
  record "task5" "FAIL" "must match: awk '{print \$1}' access.log | sort | uniq -c | sort -rn | head -3"
fi

# Task 6 — most-requested page
if [ -f "$RESULTS/task6.txt" ] && [ "$(saved task6.txt | squeeze | sed '/^$/d')" = "$(printf '%s\n' "$exp_toppage" | squeeze)" ]; then
  record "task6" "PASS" "most-requested page: $(printf '%s' "$exp_toppage" | awk '{print $2}')"
else
  record "task6" "FAIL" "must match: awk '{print \$7}' access.log | sort | uniq -c | sort -rn | head -1"
fi

# Task 7 — every 4xx/5xx error line
if [ -f "$RESULTS/task7.txt" ]; then
  got_errcount=$(saved task7.txt | grep -c '')
  if [ "$(saved task7.txt)" = "$exp_errors" ]; then
    record "task7" "PASS" "$exp_errcount error lines extracted"
  else
    record "task7" "FAIL" "expected $exp_errcount lines (got $got_errcount) — run: grep -E ' [45][0-9][0-9] ' access.log > results/task7.txt"
  fi
else
  record "task7" "FAIL" "results/task7.txt missing — see Section 7"
fi

# ════════════════════════════════════════════════════════════
section "Challenge"

# Challenge A — failed logins (count + offending IP)
if [ -f "$RESULTS/challengeA.txt" ]; then
  fl_ip="45.9.148.99"
  fl_count=$(grep '"POST /login' "$LOG" | grep -c ' 401 ' | trim)
  if grep -q "$fl_ip" "$RESULTS/challengeA.txt" && grep -qw "$fl_count" "$RESULTS/challengeA.txt"; then
    record "challengeA" "PASS" "$fl_count failed logins, all from $fl_ip"
  else
    record "challengeA" "FAIL" "expected count $fl_count and IP $fl_ip — grep '\"POST /login' | grep ' 401 ' | awk '{print \$1}' | sort | uniq -c"
  fi
else
  record "challengeA" "FAIL" "results/challengeA.txt missing — see Challenge A"
fi

# Challenge B — report.sh + report.txt
challengeB_ok=true
b_reason=""
if [ ! -f "report.sh" ]; then
  challengeB_ok=false; b_reason="report.sh missing"
elif [ ! -f "report.txt" ]; then
  challengeB_ok=false; b_reason="report.txt missing — run: bash report.sh access.log"
else
  # (1) the committed report.txt must carry the five real fields
  for needle in "$exp_total" "$exp_404" "$exp_500" "$exp_topip" "/index.html"; do
    grep -q "$needle" report.txt || { challengeB_ok=false; b_reason="report.txt missing field '$needle'"; }
  done
  # (2) hard-code catch: run report.sh on a RENAMED, distinct log in a temp
  #     dir and confirm its output reflects that log, not access.log.
  if $challengeB_ok; then
    tmp=$(mktemp -d)
    {
      echo '9.9.9.9 - - [13/Jul/2026:09:00:00 +0700] "GET /z.html HTTP/1.1" 200 10'
      echo '9.9.9.9 - - [13/Jul/2026:09:00:01 +0700] "GET /z.html HTTP/1.1" 200 10'
      echo '8.8.8.8 - - [13/Jul/2026:09:00:02 +0700] "GET /y.html HTTP/1.1" 404 10'
      echo '1.1.1.1 - - [13/Jul/2026:09:00:03 +0700] "GET /w.html HTTP/1.1" 500 10'
    } > "$tmp/renamed.log"
    ( cd "$tmp" && bash "$ROOT/report.sh" renamed.log >/dev/null 2>&1 )
    if [ -f "$tmp/report.txt" ] && grep -q "9.9.9.9" "$tmp/report.txt" \
       && grep -q "/z.html" "$tmp/report.txt" && ! grep -q "203.0.113.77" "$tmp/report.txt"; then
      : # good — report.sh honoured $1
    else
      challengeB_ok=false; b_reason="report.sh ignores \$1 (hard-coded access.log?)"
    fi
    rm -rf "$tmp"
  fi
fi
if $challengeB_ok; then
  record "challengeB" "PASS" "report.sh reads \$1 and report.txt has all five fields"
else
  record "challengeB" "FAIL" "$b_reason"
fi

# Challenge C — rank the 404 pages (stretch)
if [ -f "$RESULTS/challengeC.txt" ]; then
  top404=$(grep ' 404 ' "$LOG" | awk '{ print $7 }' | sort | uniq -c | sort -rn | head -1 | awk '{ print $2 }')
  if [ "$(saved challengeC.txt | squeeze | sed '/^$/d' | head -1 | awk '{print $2}')" = "$top404" ]; then
    record "challengeC" "PASS" "404 paths ranked; busiest = $top404"
  else
    record "challengeC" "FAIL" "top not-found path should be $top404 — grep ' 404 ' access.log | awk '{print \$7}' | sort | uniq -c | sort -rn"
  fi
else
  record "challengeC" "FAIL" "results/challengeC.txt missing — see Challenge C"
fi

# ════════════════════════════════════════════════════════════
TOTAL=$((PASS + FAIL))

# Write report.json (strip trailing comma from the item list)
items=${JSON_ITEMS%,}
{
  echo "{"
  echo "  \"score\": $PASS,"
  echo "  \"total\": $TOTAL,"
  echo "  \"results\": [$items]"
  echo "}"
} > "$JSON"

echo ""
echo "=============================================="
echo -e "  Score: ${GREEN}${PASS}${NC} / ${TOTAL}   |   ${RED}${FAIL}${NC} failed"
echo "=============================================="
echo "📄 Report: $JSON"
echo ""
if [ "$FAIL" -eq 0 ]; then
  echo -e "${GREEN}🎉 All tasks passed! Run: bash submit.sh${NC}"
else
  echo -e "${YELLOW}⚠️  Fix failing tasks, then run bash check.sh again.${NC}"
fi

exit 0
