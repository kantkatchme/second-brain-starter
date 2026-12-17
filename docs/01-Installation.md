# 01 · Installation Schritt für Schritt

Zeitbedarf: etwa 30 Minuten. Alle Befehle laufen in einer **normalen** PowerShell (nicht „Als Administrator“), wenn nicht anders angegeben.

## 0 · Voraussetzungen
- Windows 10 (ab 21H2) oder Windows 11
- ChatGPT-Abo mit Codex-Zugang (Plus oder höher)
- **winget** (App-Installer). Prüfen:
  ```powershell
  winget --version
  ```
  Fehlt der Befehl, im Microsoft Store „App-Installer“ installieren oder aktualisieren.

## 1 · Repo herunterladen
Ein GitHub-Konto brauchst du nicht.

**Variante A, ohne Git (empfohlen):** <https://github.com/kantkatchme/second-brain-starter> öffnen → grüner Knopf „Code“ → „Download ZIP“ → nach `Dokumente\second-brain-starter` entpacken (Ordner ggf. von `second-brain-starter-main` umbenennen). Dann einmal in PowerShell ausführen, damit Windows die Skripte nicht als „aus dem Internet“ blockiert:
```powershell
cd $HOME\Documents\second-brain-starter
Get-ChildItem -Recurse | Unblock-File
```

**Variante B, mit Git** (später leichter zu aktualisieren mit `git pull`):
```powershell
winget install --id Git.Git -e
# neues PowerShell-Fenster öffnen
cd $HOME\Documents
git clone https://github.com/kantkatchme/second-brain-starter.git
cd second-brain-starter
```

**Aktualisieren:** Neue Version herunterladen und `setup.ps1 -SkipInstall` erneut ausführen. Das Skript ergänzt nur fehlende Dateien, deine Notizen bleiben unverändert. Geänderte Skills oder eine neue `AGENTS.md` kopierst du bei Bedarf von Hand aus `vault-template`.

## 2 · Setup-Skript ausführen
```powershell
powershell -ExecutionPolicy Bypass -File .\setup\setup.ps1 -Name "DeinName"
```

Das Skript erledigt:
| Schritt | Was |
|---|---|
| Programme | `Git.Git`, `Obsidian.Obsidian`, `OpenJS.NodeJS.LTS` und die ChatGPT-Desktop-App (Store-ID `9PLM9XGG6VKS`) per winget |
| Codex CLI | setzt die Ausführungsrichtlinie für deinen Benutzer auf `RemoteSigned` (nur wenn nötig), dann `npm install -g @openai/codex` |
| Vault | kopiert `vault-template` nach `Dokumente\SecondBrain`. Vorhandene Dateien bleiben unverändert |
| Git | `git init` im Vault und ein erster Stand |

Optionen:
- `-VaultPath "D:\Notizen\Brain"`: anderer Ort für den Vault
- `-SkipInstall`: nur den Vault anlegen
- `-NoApp`: ohne Desktop-App (nur CLI)
- `-NoCli`: ohne CLI (dann ohne Windows-Zeitpläne, siehe 04)

Das Skript lässt sich gefahrlos ein zweites Mal ausführen. Der Store kann beim ersten Mal nach einer Anmeldung fragen. Schlägt die App-Installation fehl, installierst du die ChatGPT-App von Hand aus dem Microsoft Store (Herausgeber: OpenAI).

## 3 · Obsidian einrichten
1. Obsidian starten → **„Ordner als Vault öffnen“** → `Dokumente\SecondBrain`
2. Auf die Frage, ob du dem Autor vertraust: „Vertrauen“ (sonst lassen sich Community-Plugins nicht nutzen)
3. **Einstellungen → Kernerweiterungen:** „Tägliche Notizen“ und „Vorlagen“ einschalten. Die Einstellungen dafür (Ordner `Daily`, Vorlage `Templates/Daily note`) sind schon gesetzt
4. **Einstellungen → Community-Plugins** → „Eingeschränkten Modus ausschalten“ → „Durchsuchen“ → **Dataview** → Installieren → Aktivieren
5. Optional: Plugin **Homepage** und dort `Cockpit` als Startseite eintragen
6. Empfohlen: Plugin **Git** (von Vinzent). In den Plugin-Einstellungen „Auto commit-and-sync interval“ auf z. B. 30 Minuten stellen und „Push“ deaktivieren (es gibt kein Online-Repo). Dann ist alle 30 Minuten ein Stand gesichert, auch wenn Codex interaktiv etwas ändert
7. Öffne `Cockpit`: Es zeigt das Beispielprojekt und die offenen Aufgaben

## 4 · Codex in der Desktop-App
1. ChatGPT-Desktop-App starten und anmelden
2. Zu **Codex** wechseln → Projekt/Ordner öffnen → `Dokumente\SecondBrain`
3. Beim ersten Mal fragt Codex nach Berechtigungen. Empfehlung: Standard-Sandbox (Schreiben nur im Projektordner, bei allem anderen fragt Codex nach)
4. Erste Nachricht: `$start` → Codex legt die heutige Daily an und fasst den Stand zusammen
5. Zweite Nachricht: `Interview mich in 5 Fragen und füll den Abschnitt „Über mich“ in AGENTS.md aus.`

## 5 · Codex CLI (für Zeitpläne und Fernzugriff)
Neues PowerShell-Fenster:
```powershell
codex --version
cd $HOME\Documents\SecondBrain
codex
```
Beim ersten Start „Sign in with ChatGPT“ wählen. Der Browser öffnet sich, danach bist du angemeldet. Mit `/quit` beenden. Ab jetzt kann auch `codex exec` (für Zeitpläne) die Anmeldung nutzen.

Nützlich in der CLI:
- `/skills`: listet die Skills; aufrufen mit `$start`, `$ende` usw.
- `/mcp`: zeigt verbundene MCP-Server
- `/plugins`: Plugins wie Gmail installieren (siehe 02)

## 6 · Weiter
- Gmail und Kalender: [02-Gmail-und-Kalender.md](02-Gmail-und-Kalender.md)
- Handy und Fernzugriff: [03-Remote-und-Handy.md](03-Remote-und-Handy.md)
- Zeitpläne: [04-Automatik.md](04-Automatik.md)
- Abhaken: [05-Checkliste.md](05-Checkliste.md)
