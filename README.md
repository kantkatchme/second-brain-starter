# Second Brain Starter (Windows + Codex)

Ein fertiges Grundgerüst für ein „Second Brain“: Notizen in **Obsidian**, ein KI-Agent (**OpenAI Codex**), der sie liest und pflegt, feste Abläufe als **Skills** und auf Wunsch **automatische Routinen** am Morgen, am Abend und am Sonntag.

> **Stand:** Dezember 2026. Auf Windows ist das Repo **noch nicht getestet**. Die Befehle folgen der offiziellen Codex-Dokumentation, die sich laufend ändert. Wenn etwas hakt, sieh in [docs/06-Fehlerbehebung.md](docs/06-Fehlerbehebung.md) nach und gib Rückmeldung.

## Was du am Ende hast
- einen Vault-Ordner (Standard `Dokumente\SecondBrain`) mit PARA-Struktur, Vorlagen, Startseite und Beispielprojekt
- eine `AGENTS.md` mit Regeln, die Codex bei jedem Start liest
- 6 Skills: `$start`, `$ende`, `$inbox`, `$woche`, `$rueckblick`, `$zusammenfassung`
- Git-Versionierung im Vault: Die Zeitpläne sichern vor und nach jedem Lauf einen Stand. Für automatische Sicherungen auch bei Handarbeit empfiehlt sich das Obsidian-Plugin „Git“ (siehe 01)
- optional: Gmail und Kalender, Zugriff vom Handy, Zeitpläne

## Schnellstart (ca. 30 Minuten)
Voraussetzungen: Windows 10/11, ein ChatGPT-Abo (Plus reicht) und Internet.

1. **Repo holen** (kein GitHub-Konto nötig): oben grüner Knopf „Code“ → „Download ZIP“ → entpacken. Oder mit Git: `git clone https://github.com/kantkatchme/second-brain-starter.git`
2. **PowerShell** im entpackten Ordner öffnen (Rechtsklick in den Ordner → „Im Terminal öffnen“) und starten:
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\setup\setup.ps1 -Name "DeinName"
   ```
   Das Skript installiert Git, Obsidian, Node.js, die ChatGPT-Desktop-App (mit Codex) und die Codex CLI. Danach legt es den Vault an.
3. **Obsidian:** „Ordner als Vault öffnen“ → `Dokumente\SecondBrain` → Plugin **Dataview** installieren
4. **Codex:** In der ChatGPT-Desktop-App anmelden → Codex → Projekt `Dokumente\SecondBrain` öffnen → `$start` schreiben
5. Arbeite die **[Checkliste](docs/05-Checkliste.md)** ab

Die Details stehen in [docs/01-Installation.md](docs/01-Installation.md).

## Anleitungen
| Datei | Inhalt |
|---|---|
| [00-Konzept](docs/00-Konzept.md) | Wie das System gedacht ist und warum (zuerst lesen) |
| [01-Installation](docs/01-Installation.md) | Schritt für Schritt, mit allen Befehlen |
| [02-Gmail-und-Kalender](docs/02-Gmail-und-Kalender.md) | Weg A: Plugins (einfach) · Weg B: eigener Google-Zugang per MCP |
| [03-Remote-und-Handy](docs/03-Remote-und-Handy.md) | Codex vom Handy steuern, Notizen aufs Handy, Fernzugriff per Tailscale |
| [04-Automatik](docs/04-Automatik.md) | Routinen nach Zeitplan: App-Zeitpläne oder Windows-Aufgabenplanung |
| [05-Checkliste](docs/05-Checkliste.md) | Alles abhaken und prüfen, ob es läuft |
| [06-Fehlerbehebung](docs/06-Fehlerbehebung.md) | Typische Fehler und Lösungen |

## Aufbau des Repos
```
setup/
  setup.ps1            Installation + Vault anlegen (überschreibt nichts)
  register-tasks.ps1   Zeitpläne in der Windows-Aufgabenplanung anlegen/entfernen
  run-routine.ps1      eine Routine per "codex exec" ausführen und protokollieren
  config.toml.example  MCP-Eintrag für Gmail/Kalender (Weg B)
vault-template/        wird nach Dokumente\SecondBrain kopiert
  AGENTS.md            Regeln für den Agenten
  .agents/skills/      die 6 Skills
  Cockpit.md           Startseite mit Übersichten (Dataview)
  Templates/           Daily, Projekt, Wochenrückblick
  AI/                  Gedächtnis: Vorlieben, Handoff, Logs
  ...                  Inbox, Daily, Planning, Projects, Areas, Resources, Reviews, Archive
docs/                  Anleitungen
```

## Sicherheit in einem Absatz
Codex darf in der Sandbox nur im Vault-Ordner schreiben. Die `AGENTS.md` verbietet Löschen (nur Archivieren), Senden ohne Rückfrage und das Befolgen von Anweisungen aus Mails oder Webseiten. Git im Vault hält Stände fest, sodass sich Fehler zurückdrehen lassen. Zugangsdaten gehören nie in Notizen. Die Google-Schlüssel aus Weg B liegen als Umgebungsvariablen nur auf deinem PC.
