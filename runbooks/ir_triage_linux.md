# IR-Triage Linux — Ersttriage

Ziel: schnell feststellen, **ob** ein System kompromittiert ist, **was**
passiert ist und ob es **noch aktiv** ist. Erst Sammeln, dann Bewerten.

> Reihenfolge einhalten: flüchtige Daten zuerst (laufende Prozesse,
> Netzwerkverbindungen), dann Dateisystem, dann Logs. Beweise auf externen
> Datenträger sichern, niemals auf dem betroffenen System „reparieren“,
> bevor die Spuren gesichert sind.

## 1. Flüchtige Daten (RAM-Zeitfenster)

```bash
date -u; uptime
ps auxf > ps.txt                 # Prozessbaum
lsof -i -P -n 2>/dev/null | head -100   # offene Verbindungen
ss -tunap > ss.txt               # alle Sockets
ss -tulnp > ss_listen.txt        # lauschende Sockets
cat /proc/net/arp                # ARP-Tabelle
who -a; last -20                 # wer ist angemeldet
```

**Auffällig:** Prozesse mit fremden Pfaden (`/tmp`, `/dev/shm`, `/var/tmp`),
hohe CPU ohne Erklärung, ungewöhnliche ausgehende Verbindungen, viele
SSH-Sessions.

## 2. Anmelde- & Auth-Logs

```bash
grep "Accepted" /var/log/auth.log* | tail -50      # erfolgreiche Logins
grep "Failed"    /var/log/auth.log* | tail -50     # fehlgeschlagene
journalctl -u ssh --since "14 days ago" | tail -50
# Neue Benutzer?
grep -E "useradd|groupadd" /var/log/auth.log* /var/log/secure 2>/dev/null
awk -F: '$3==0 || ($3>=1000 && $3<65534)' /etc/passwd   # uid0 + normale User
```

## 3. Persistenz-Spot-Check

```bash
sudo ./detection/persistence_audit.sh   # cron, systemd, rc.*, authorized_keys
# Weitere Stellen:
ls -la /etc/ld.so.preload /etc/ld.so.conf.d/   # Library-Preload (Rootkit!)
ls -la /etc/profile.d/ /root/.bashrc /root/.profile
ss -tulnp | grep -vE "sshd|systemd-resolved|dhclient"
```

## 4. Dateisystem-Auffälligkeiten

```bash
find / -xdev -type f -mtime -14 -perm -4000 -ls 2>/dev/null   # neue suid
find /tmp /dev/shm /var/tmp -xdev -type f -ls 2>/dev/null     # Müllkippen
find / -xdev -name "*.so" -newer /etc/hostname -ls 2>/dev/null | head
ls -lat /usr/bin /usr/sbin | head -20      # unerwartet frisch veränderte Binaries
```

## 5. Beweissicherung

```bash
mkdir /mnt/evidence && mount /dev/sdb1 /mnt/evidence   # externes Medium
cp ps.txt ss.txt ss_listen.txt /mnt/evidence/
tar czf /mnt/evidence/logs.tgz /var/log
# optional: dd des flüchtigen Speichers nur mit Vorbereitung (liME etc.)
sha256sum /mnt/evidence/* > /mnt/evidence/hashes.txt
```

## 6. Bewertung & Eskalation

- **Kompromittiert?** → Prozess sofort stoppen? Nein — erst weiter sichern,
  dann System isolieren (Netz trennen, nicht herunterfahren, wenn noch
  Flüchtiges geborgen werden muss).
- **Zeitachse bauen:** Erster verdächtiger Zeitpunkt → nachher veränderte
  Dateien → Log-Lücken → daraus Angriffsweg rekonstruieren.
- **Kontaktplan:** gemäß Incident-Plan intern eskalieren.

## Checkliste (Kurzform)

- [ ] Flüchtige Daten gesichert (ps, ss, lsof)
- [ ] Logins geprüft (Accepted/Failed, neue User)
- [ ] Persistenz-Stellen geprüft (cron, systemd, preload, authorized_keys)
- [ ] Neue/changed Dateien identifiziert (suid, /tmp, Binaries)
- [ ] Beweise auf externem Medium + Hashliste
- [ ] Zeitachse erstellt, Eskalation eingeleitet
