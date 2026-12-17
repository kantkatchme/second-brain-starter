# 03 · Handy und Fernzugriff

Drei getrennte Dinge, die oft verwechselt werden:

| Ziel | Lösung | Aufwand |
|---|---|---|
| **Codex vom Handy steuern** (Aufträge geben, Freigaben erteilen) | Fernsteuerung in der ChatGPT-App | gering |
| **Notizen auf dem Handy lesen und schreiben** | Obsidian-App + Synchronisierung | gering bis mittel |
| **Voller Zugriff auf den PC von unterwegs** (Terminal) | Tailscale + SSH | mittel, für Bastler |

Für alle drei muss der PC **an, wach und angemeldet** sein. Siehe Abschnitt D.

---

## A · Codex vom Handy steuern (offizieller Weg)
Die ChatGPT-App auf dem Handy kann Codex auf deinem PC fernsteuern. Die Arbeit passiert auf dem PC, das Handy ist nur die Fernbedienung.

1. Auf dem PC: ChatGPT-Desktop-App → **Einstellungen → Verbindungen → „Diesen Mac oder PC steuern“** (englisch: *Control this Mac or PC*) → Fernzugriff erlauben
2. Es erscheint ein **QR-Code**
3. Auf dem Handy: ChatGPT-App (neueste Version, **gleiches Konto**) → QR-Code scannen → Verbindung bestätigen
4. In der Handy-App unter Codex den PC auswählen → z. B. `$start` oder `Leg in der Inbox eine Notiz „Idee: …“ an`

Hinweise: Die Funktion wird schrittweise ausgerollt und hängt von Abo und Arbeitsbereich ab. Findest du den Menüpunkt nicht, die App aktualisieren oder Weg C nutzen.

---

## B · Notizen aufs Handy (Obsidian-App)
Obsidian gibt es für iOS und Android. Der Vault muss dafür synchronisiert werden. **Nur eine Sync-Methode gleichzeitig nutzen**, sonst entstehen Konflikte.

| Methode | Kosten | iPhone | Android | Bemerkung |
|---|---|---|---|---|
| **Obsidian Sync** | Abo | ✅ | ✅ | am einfachsten und zuverlässigsten. In Obsidian: Einstellungen → Kernerweiterungen → Sync |
| **Syncthing** | gratis | über „Möbius Sync“ | ✅ (Syncthing-Fork) | PC: `winget install --id Syncthing.Syncthing -e`. Ordner `.git` von der Synchronisierung ausschließen |
| **Remotely Save** (Community-Plugin) + OneDrive | gratis | ✅ | ✅ | im Plugin OneDrive verbinden; auf allen Geräten dasselbe Plugin |

Hinweis: Den Vault einfach in den OneDrive-Ordner zu legen, reicht für das iPhone nicht. Die iOS-App von Obsidian kann OneDrive-Ordner nicht direkt öffnen.

Schnelle Ideen vom Handy: In Obsidian mobil eine Notiz in `Inbox/` anlegen oder in der heutigen Daily unter „💭 Impulse“ eine Zeile schreiben. `$inbox` und `$start` sammeln das später ein.

---

## C · Voller Fernzugriff mit Tailscale + SSH (optional)
Tailscale baut ein privates Netz zwischen deinen Geräten auf. Am Router musst du dafür nichts freigeben.

### C1 · Tailscale
```powershell
winget install --id Tailscale.Tailscale -e
```
Tailscale starten → anmelden. Auf dem Handy die Tailscale-App mit **demselben Konto** installieren. Danach erreicht das Handy den PC über dessen Tailscale-Namen (siehe Tailscale-App, z. B. `mein-pc`).

### C2 · SSH-Server unter Windows (PowerShell **als Administrator**)
```powershell
Add-WindowsCapability -Online -Name OpenSSH.Server~~~~0.0.1.0
Start-Service sshd
Set-Service -Name sshd -StartupType Automatic
```
Bei der Installation entsteht eine Firewall-Regel für Port 22. Öffne Port 22 **niemals** am Router. Der Zugriff läuft nur über Tailscale.

### C3 · Vom Handy verbinden
SSH-App installieren (z. B. Termius, iOS und Android) → neuer Host:
- Adresse: Tailscale-Name des PCs
- Benutzer: dein Windows-Benutzername (bei Microsoft-Konten der Ordnername unter `C:\Users\`)
- Passwort: dein Windows-Passwort (fortgeschritten: SSH-Schlüssel statt Passwort)

Dann:
```powershell
cd $HOME\Documents\SecondBrain
codex
```

Remotedesktop (RDP) wäre eine Alternative, gibt es als Ziel aber nur bei **Windows Pro**, nicht bei Home.

---

## D · PC wach halten
Fernsteuerung, Zeitpläne und SSH brauchen einen laufenden PC.
- **Einstellungen → System → Energie:** „Bildschirm aus“ ist egal, aber „Energiesparmodus“ bei Netzbetrieb auf **Nie** (Desktop-PC) oder auf eine lange Zeit
- Per Befehl (nur bei Netzbetrieb):
  ```powershell
  powercfg /change standby-timeout-ac 0
  ```
- Ein **gesperrter** Bildschirm ist kein Problem, eine **Abmeldung** schon
- Laptop: Zeitpläne holen verpasste Läufe nach dem Aufwachen nach (siehe 04). Die Fernsteuerung klappt nur bei offenem Deckel bzw. ohne Ruhezustand
