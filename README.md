# blue-team-lab

Detektions-Skripte, Incident-Response-Runbooks und Hardening-Check-Listen —
unser Werkzeugkasten für die Verteidigungsseite.

## Repo-Map

```
blue-team-lab/
├── detection/   # Detektions- & Audit-Skripte (Linux-Fokus)
├── runbooks/    # IR-Triage-Runbooks (Linux & Windows)
└── hardening/   # Hardening-Check-Listen
```

## Inhalte

| Datei | Zweck |
|-------|-------|
| `detection/auth_log_anomaly.sh`      | Fehlgeschlagene Logins nach Quell-IP (Auth-Log) |
| `detection/persistence_audit.sh`     | Spot-Check gängiger Persistenz-Stellen (Linux) |
| `detection/open_ports_baseline.py`   | Listening-Ports gegen Baseline vergleichen (diff) |
| `runbooks/ir_triage_linux.md`        | IR-Ersttriage für Linux-Systeme |
| `runbooks/ir_triage_windows.md`      | IR-Ersttriage für Windows-Systeme |
| `hardening/linux_checklist.md`       | Linux-Hardening-Check-Liste |

## Nutzung

```bash
# Top-Quellen für fehlgeschlagene Logins anzeigen
sudo ./detection/auth_log_anomaly.sh /var/log/auth.log

# Persistenz-Spot-Check
sudo ./detection/persistence_audit.sh

# Port-Baseline: erst speichern, später diffen
./detection/open_ports_baseline.py save
./detection/open_ports_baseline.py diff
```

## Grundsätze

- **Erst Baseline, dann Abweichung** — nur so sind Anomalien erkennbar.
- Skripte sind bewusst simpel und lesbar: schnell verstehen, schnell anpassen.
- Findings immer gegen mehrere Quellen verifizieren (Logs, Prozesse, Dateien).

## Lizenz

MIT — siehe [LICENSE](LICENSE).
