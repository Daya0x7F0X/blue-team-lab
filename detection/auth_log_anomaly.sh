#!/usr/bin/env bash
#
# auth_log_anomaly.sh — Top-Quellen für fehlgeschlagene Logins aus einem
# Auth-Log (z. B. /var/log/auth.log, /var/log/secure).
#
# Usage: sudo ./auth_log_anomaly.sh /var/log/auth.log
set -uo pipefail

log="${1:-/var/log/auth.log}"
lines="${2:-500}"

echo "== Fehlgeschlagene Logins nach Quell-IP (letzte ${lines} Zeilen) =="
tail -n "$lines" "$log" \
  | grep -i "failed password" \
  | sed -n 's/.*from \([^ ]*\).*/\1/p' \
  | sort | uniq -c | sort -rn | head -20

echo
echo "== Erfolgreiche Logins (letzte ${lines} Zeilen) =="
tail -n "$lines" "$log" \
  | grep -iE "accepted (password|publickey)" \
  | sed -n 's/.*for \([^ ]*\) from \([^ ]*\).*/\2 -> \1/p' \
  | sort | uniq -c | sort -rn | head -20
