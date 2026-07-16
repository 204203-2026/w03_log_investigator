#!/usr/bin/env bash
# =============================================================
# w03_log_investigator — init.sh
# Builds the lab workspace and generates access.log
# Run once: bash init.sh
# =============================================================
# Ubuntu target: GNU coreutils / GNU awk-or-mawk / bash. The log
# generator below uses only integer arithmetic (no rand()), so the
# file is byte-for-byte identical on every machine and in CI — that
# is what makes the autograder's expected answers deterministic.

set -e

RESULTS="results"
LOG="access.log"

# ── Guard: don't run twice ────────────────────────────────────
if [ -f ".initialized" ]; then
  echo "⚠️  Lab already initialized."
  echo "   To reset: rm -rf results/ access.log report.txt .initialized && bash init.sh"
  exit 0
fi

echo "🚀 Initializing w03_log_investigator — Web Server Log Investigator..."

mkdir -p "$RESULTS"

# ── Generate access.log (Common Log Format) ───────────────────
# Seeded story (all counts fixed and reproducible):
#   • 203.0.113.77   — one IP hammering /index.html   (clear top IP)
#   • 45.9.148.99    — 404 burst on /wp-login.php & /admin.php,
#                       plus 8 failed POST /login (401) attempts
#   • a handful of 500s on /products.html
#   • /index.html    — obvious most-requested page
generate_log() {
  awk 'BEGIN {
    n = 0
    # ── normal traffic ──────────────────────────────────────
    for (i = 0; i < 800; i++) arr[n++] = "203.0.113.77|GET|/index.html|200|2326"
    for (i = 0; i < 300; i++) arr[n++] = "198.51.100.10|GET|/products.html|200|1841"
    for (i = 0; i < 250; i++) arr[n++] = "198.51.100.23|GET|/about.html|200|1543"
    for (i = 0; i < 200; i++) arr[n++] = "203.0.113.5|GET|/contact.html|200|1122"
    for (i = 0; i < 150; i++) arr[n++] = "203.0.113.42|GET|/style.css|200|894"
    for (i = 0; i < 120; i++) arr[n++] = "192.0.2.11|GET|/app.js|200|1310"
    for (i = 0; i <  90; i++) arr[n++] = "192.0.2.88|GET|/favicon.ico|200|512"
    for (i = 0; i <  60; i++) arr[n++] = "198.51.100.77|GET|/images/logo.png|200|20481"
    # ── attacker: 404 burst + failed logins ─────────────────
    for (i = 0; i <  40; i++) arr[n++] = "45.9.148.99|GET|/wp-login.php|404|505"
    for (i = 0; i <  25; i++) arr[n++] = "45.9.148.99|GET|/admin.php|404|505"
    for (i = 0; i <   8; i++) arr[n++] = "45.9.148.99|POST|/login|401|173"
    # ── a few mistyped-path 404s and server 500s ────────────
    for (i = 0; i <   7; i++) arr[n++] = "198.51.100.10|GET|/home.html|404|505"
    for (i = 0; i <   5; i++) arr[n++] = "198.51.100.10|GET|/products.html|500|617"
    N = n
    # Deterministic interleave: P is coprime to N (=2055=3*5*137),
    # so (k*P) % N visits every index exactly once — a fixed,
    # rand-free shuffle so the log is not just sorted blocks.
    P = 791
    for (k = 0; k < N; k++) {
      idx = (k * P) % N
      split(arr[idx], f, "|")
      sec = k
      hh = 9 + int(sec / 3600)
      mm = int((sec % 3600) / 60)
      ss = sec % 60
      ts = sprintf("13/Jul/2026:%02d:%02d:%02d +0700", hh, mm, ss)
      printf "%s - - [%s] \"%s %s HTTP/1.1\" %s %s\n", f[1], ts, f[2], f[3], f[4], f[5]
    }
  }'
}

generate_log > "$LOG"

# ── Mark initialized ─────────────────────────────────────────
date > ".initialized"

LINES=$(wc -l < "$LOG" | tr -d '[:space:]')

echo ""
echo "✅ Lab environment ready!"
echo ""
echo "📄 access.log   — $LINES lines of web-server log to investigate"
echo "📂 results/     — save each answer here as results/taskN.txt"
echo ""
echo "👉 Open TASKS.md and start the lab."
echo "   Run: bash check.sh   to check your answers"
echo "   Run: bash submit.sh  to submit"
