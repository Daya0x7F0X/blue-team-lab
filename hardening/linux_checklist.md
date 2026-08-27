# Linux-Hardening Check-Liste

Praktische Grundabsicherung für Linux-Server. Reihenfolge nach Priorität.

## 1. System & Pakete
- [ ] Distribution mit Security-Updates; `unattended-upgrades` für Sicherheits-Patches
- [ ] Nicht benötigte Dienste/Pakete deinstalliert (`systemctl list-unit-files`)
- [ ] Kernel & Pakete aktuell (`apt update && apt upgrade` regelmäßig)

## 2. Zugriff & Accounts
- [ ] Root-Login via SSH deaktiviert (`PermitRootLogin no`)
- [ ] SSH nur mit Keys, `PasswordAuthentication no`, `MaxAuthTries 3`
- [ ] `AllowUsers/AllowGroups` auf benötigte Nutzer begrenzt
- [ ] Kein gemeinsames Passwort; starke Passwörter / Passwort-Richtlinie
- [ ] Unbenutzte Accounts gesperrt (`usermod -L`), `nologin`-Shell für Dienst-User
- [ ] sudo: nur benötigte Rechte, `NOPASSWD` vermeiden, sudoers-Rechte 440

## 3. Netzwerk & Firewall
- [ ] Firewall aktiv (nftables/ufw/firewalld), Default-Deny für eingehend
- [ ] Nur benötigte Ports offen; SSH nur aus erlaubten Netzen (optional fail2ban)
- [ ] Unnötige Dienste nicht auf 0.0.0.0 lauschen lassen (Bind auf localhost)

## 4. Audit & Logging
- [ ] `auditd` installiert/aktiv, Regeln für wichtige Systemcalls/Dateien
- [ ] Logs an zentrale Stelle (SIEM/syslog) weitergeleitet — sonst Löschen/Killen
- [ ] Log-Rotation aktiv; `auth.log`, `syslog`, Kernel-Logs geprüft

## 5. Dateisystem & Dateien
- [ ] `/tmp` mit `noexec,nosuid` (wo umsetzbar), `/home` mit `nosuid`
- [ ] Welt-schreibbare Dateien ohne Sticky-Bit prüfen (`find / -xdev -perm -0002`)
- [ ] Neue SUID-Dateien regelmäßig prüfen (Baseline-Diff)
- [ ] Wichtige Systemdateien immutable, wo sinnvoll (`chattr +i`)

## 6. Dienste
- [ ] Dienste mit minimalen Rechten (dedizierte User, kein Root)
- [ ] Web-/App-Dienste: Header, TLS-Konfiguration, keine Default-Credentials
- [ ] Datenbanken nicht öffentlich erreichbar; starke Auth; Backups verschlüsselt

## 7. Wartung
- [ ] Monatliche Überprüfung: offene Ports (siehe `open_ports_baseline.py`),
      neue User, Persistenz-Stellen (siehe `persistence_audit.sh`)
- [ ] Incident-/Notfallplan vorhanden (wer, wann, wie)

## Faustregel

Absichern ist ein Prozess, kein einmaliger Schritt — Baseline speichern,
regelmäßig diffen, Änderungen verstehen.
