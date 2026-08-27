# IR-Triage Windows — Ersttriage

Ziel: schnell feststellen, **ob** ein System kompromittiert ist und **was**
passiert ist. Erst flüchtige Daten, dann Persistenz, dann Logs.

> Flüchtige Daten zuerst sammeln (Prozesse, Netzwerk, Anmeldungen), bevor das
> System isoliert wird. Beweise niemals auf dem betroffenen System ablegen.

## 1. Flüchtige Daten (PowerShell als Admin)

```powershell
Get-Date -Format "u"; Get-Uptime
Get-Process | Sort-Object CPU -Descending | Select-Object -First 30 |
  Format-Table Id,ProcessName,Path,CPU,StartTime -AutoSize
Get-NetTCPConnection | Where-Object State -eq "Established" |
  Sort-Object RemoteAddress | Format-Table -AutoSize
Get-NetTCPConnection -State Listen | Format-Table -AutoSize
Get-Service | Where-Object Status -eq "Running" | Format-Table Name,DisplayName,StartType
whoami; quser 2>$null; Get-LocalUser | Format-Table Name,Enabled,LastLogon
```

**Auffällig:** Prozesse aus `C:\Users\*\AppData\`, `C:\Windows\Temp`,
`C:\ProgramData\*` (untypisch), PowerShell/rundll32/mshta mit fremden
Argumenten, ausgehende Verbindungen zu unbekannten IPs.

## 2. Persistenz-Stellen

```powershell
Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run",
  "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Run",
  "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run"
schtasks /query /fo LIST /v | Select-String -Pattern "TaskName|Task To Run" -Context 0,1
# Startup-Ordner
Get-ChildItem "$env:ProgramData\Microsoft\Windows\Start Menu\Programs\StartUp",
  "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\StartUp" -ErrorAction SilentlyContinue
# Dienst-Binärpfade auffällig?
Get-CimInstance Win32_Service | Where-Object { $_.PathName -match "Temp|ProgramData|AppData" } |
  Format-Table Name,PathName
```

## 3. Anmeldungen & neue Konten

```powershell
# Letzte Logins (Security-Log 4624/4625 benötigt ggf. Admin/Log-Zugriff)
Get-WinEvent -FilterHashtable @{LogName="Security"; Id=4624} -MaxEvents 50 |
  Select-Object TimeCreated, @{n="User";e={$_.Properties[5].Value}},
    @{n="Source";e={$_.Properties[18].Value}} | Format-Table -AutoSize
Get-LocalUser | Format-Table Name,Enabled
# Administratoren-Gruppe
Get-LocalGroupMember "Administratoren" | Format-Table Name
```

## 4. Dateien & Beweise

```powershell
# Neu erstellte/suspekte Dateien in Temp-Verzeichnissen
Get-ChildItem C:\Windows\Temp, $env:TEMP -Recurse -File -ErrorAction SilentlyContinue |
  Sort-Object LastWriteTime -Descending | Select-Object -First 25 FullName,LastWriteTime
# Alternate Data Streams (z. B. von Downloads)
Get-ChildItem -Recurse -Force -ErrorAction SilentlyContinue | Get-Item -Stream * |
  Where-Object Stream -ne ':$DATA' | Select-Object -First 20
# Sicherung der Logs (externes Medium)
Copy-Item C:\Windows\System32\winevt\Logs\* E:\evidence\
```

## 5. Bewertung & Eskalation

- **Zeitachse:** erster verdächtiger Login/Prozess → nachfolgende Aktionen →
  Log-Lücken → Angriffsweg rekonstruieren.
- **Isolieren:** Netzwerk trennen, System anlassen (Speicher-Bergung), dann
  forensisches Image erstellen (z. B. FTK Imager / dd).
- **Eskalation:** gemäß Incident-Plan; Kontaktperson, Fallnummer, Zeitrahmen.

## Checkliste (Kurzform)

- [ ] Prozesse/Netzwerk/Services erfasst (flüchtige Daten)
- [ ] Persistenz geprüft (Run-Keys, Tasks, Startup, Dienste)
- [ ] Logins + neue Konten + Admin-Gruppe geprüft
- [ ] Suspekte Dateien/Streams identifiziert
- [ ] Logs/Images gesichert, Zeitachse erstellt
- [ ] Eskalation eingeleitet
