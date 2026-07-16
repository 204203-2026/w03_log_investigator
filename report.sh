#!/usr/bin/env bash
# report.sh — summarise a web server log
logfile="$1"
if [ ! -f "$logfile" ]; then
  echo "Error: file not found: $logfile"
  exit 1
fi
{
echo "=== Log Report for $logfile ==="
echo "Total requests: $(wc -l < "$logfile")"
echo "404 responses: $(grep -c ' 404 ' "$logfile")"
echo -n "Top IP: "
grep -oE "^[0-9.]+" "$logfile" | sort | uniq -c | sort -rn | head -n 1
} > report.txt
echo "Report written to report.txt"
