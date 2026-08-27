#!/usr/bin/env bash
#
# persistence_audit.sh — Spot-Check gängiger Persistenz-Stellen auf Linux.
# Zeigt Kandidaten, die ein Analyst manuell bewerten muss.
#
# Usage: sudo ./persistence_audit.sh
set -uo pipefail

echo "== /etc/cron* =="
ls -la /etc/cron* 2>/dev/null | grep -v "^d" | grep -v "total"

echo
echo "== user crontabs =="
ls -la /var/spool/cron/crontabs 2>/dev/null

echo
echo "== systemd-units, die in den letzten 14 Tagen geändert wurden =="
find /etc/systemd/system -name '*.service' -mtime -14 -exec ls -la {} \; 2>/dev/null

echo
echo "== rc.local / init-Skripte =="
ls -la /etc/rc.local /etc/init.d/ 2>/dev/null | grep -v "^d" | grep -v total

echo
echo "== ssh authorized_keys (nur Pfade) =="
grep -r "authorized_keys" /etc/ssh/sshd_config 2>/dev/null | grep -v "^#"
for h in /root /home/*; do
  [ -f "$h/.ssh/authorized_keys" ] && echo "$h/.ssh/authorized_keys"
done
