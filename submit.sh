#!/usr/bin/env bash
# =============================================================
# w03_log_investigator — submit.sh
# Validates report.json, then commits and pushes to GitHub.
# =============================================================

ROOT=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
cd "$ROOT" || exit 1

JSON="results/report.json"

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo "=============================================="
echo "  w03_log_investigator — Submit"
echo "=============================================="
echo ""

# Guard 1: report.json must exist
if [ ! -f "$JSON" ]; then
  echo -e "${RED}❌ $JSON not found.${NC}"
  echo "   Run: bash check.sh first."
  exit 1
fi

# Guard 2: read score/total from report.json
SCORE=$(grep -o '"score":[[:space:]]*[0-9]\+' "$JSON" | grep -o '[0-9]\+')
TOTAL=$(grep -o '"total":[[:space:]]*[0-9]\+' "$JSON" | grep -o '[0-9]\+')
FAILS=$(grep -o '"status":[[:space:]]*"fail"' "$JSON" | grep -c '')

echo "report.json reports: ${SCORE:-0} / ${TOTAL:-?} passing"

if [ "${FAILS:-0}" -gt 0 ]; then
  echo -e "${YELLOW}⚠️  $FAILS task(s) still failing.${NC}"
  read -r -p "Submit anyway? (y/N): " confirm
  [[ "$confirm" =~ ^[Yy]$ ]] || { echo "Cancelled."; exit 0; }
fi

# Guard 3: must be inside a git repo
if ! git rev-parse --is-inside-work-tree > /dev/null 2>&1; then
  echo -e "${RED}❌ Not inside a Git repository. Clone from GitHub first.${NC}"
  exit 1
fi

# Stage the graded deliverables
echo ""
echo "📦 Preparing submission..."
git add results/ 2>/dev/null || true
[ -f report.sh ]  && git add report.sh  2>/dev/null || true
[ -f report.txt ] && git add report.txt 2>/dev/null || true
[ -f about_me.txt ] && git add about_me.txt 2>/dev/null || true

if git diff --cached --quiet; then
  echo -e "${YELLOW}ℹ️  No changes — already up to date.${NC}"
else
  TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')
  git commit -m "w03_log_investigator submission — Score: ${SCORE}/${TOTAL} — ${TIMESTAMP}"
  echo -e "${GREEN}✅ Committed.${NC}"
fi

echo "⬆️  Pushing to GitHub..."
git push

echo ""
echo -e "${GREEN}🎉 Submitted! Score: ${SCORE} / ${TOTAL}${NC}"
echo "   Check the Actions tab in your GitHub repository."
