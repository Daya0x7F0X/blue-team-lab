#!/usr/bin/env python3
"""
open_ports_baseline.py — vergleicht aktuell lauschende TCP-Ports mit einer
gespeicherten Baseline. Neue Listener sind ein Verdachtsmoment (z. B. Backdoor,
Rogue-Dienst) und müssen manuell bewertet werden.

Usage:
  ./open_ports_baseline.py save    # Baseline speichern
  ./open_ports_baseline.py diff    # Abweichungen anzeigen
  ./open_ports_baseline.py show    # aktuelle Ports anzeigen

Deps: ss (iproute2), Python 3.6+
"""
import json
import os
import subprocess
import sys

BASELINE = os.path.expanduser("~/.port_baseline.json")


def current_ports():
    out = subprocess.check_output(["ss", "-tln"], text=True)
    ports = set()
    for line in out.splitlines()[1:]:
        parts = line.split()
        if len(parts) >= 5 and parts[0] == "LISTEN":
            addr = parts[3]  # Local Address:Port
            port = addr.rsplit(":", 1)[-1]
            ports.add(port)
    return ports


def main():
    cmd = sys.argv[1] if len(sys.argv) > 1 else "diff"
    ports = current_ports()

    if cmd == "show":
        print("\n".join(sorted(ports)))
    elif cmd == "save":
        with open(BASELINE, "w") as f:
            json.dump(sorted(ports), f, indent=2)
        print(f"Baseline gespeichert ({len(ports)} Ports) -> {BASELINE}")
    elif cmd == "diff":
        if not os.path.exists(BASELINE):
            print("Keine Baseline vorhanden — zuerst 'save' ausführen.")
            sys.exit(1)
        old = set(json.load(open(BASELINE)))
        new = ports - old
        gone = old - ports
        if new:
            print("NEUE Listener:", ", ".join(sorted(new)))
        if gone:
            print("Weggefallen:", ", ".join(sorted(gone)))
        if not new and not gone:
            print("Keine Abweichungen.")
    else:
        print(__doc__)
        sys.exit(2)


if __name__ == "__main__":
    main()
