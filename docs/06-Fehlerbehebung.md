# 06 · Fehlerbehebung

| Problem | Ursache | Lösung |
|---|---|---|
| „Die Ausführung von Skripts ist auf diesem System deaktiviert“ | PowerShell-Richtlinie | Skripte immer mit `powershell -ExecutionPolicy Bypass -File …` starten. Für den Befehl `codex`: `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned` |
| Skript startet nicht, Warnung „aus dem Internet“ | ZIP-Download ist markiert | im Repo-Ordner `Get-ChildItem -Recurse \| Unblock-File` |
| `winget` unbekannt | App-Installer fehlt oder ist veraltet | Microsoft Store → „App-Installer“ aktualisieren |
| winget installiert eine falsche „Codex“-App | Suche per Name trifft eine fremde App | immer die ID nutzen: `winget install --id 9PLM9XGG6VKS -s msstore`, oder ChatGPT im Store installieren (Herausgeber OpenAI) |
| Store-Installation schlägt fehl | Store-Dienste deaktiviert oder nicht angemeldet | Microsoft Store einmal öffnen und anmelden, dann erneut. Sonst ChatGPT-App von Hand installieren |
| `codex` / `npm` / `git` nach der Installation „nicht gefunden“ | PATH erst in neuen Fenstern aktuell | neues PowerShell-Fenster öffnen; notfalls abmelden und neu anmelden |
| `codex exec` meldet „not inside a trusted directory“ / Git-Repo fehlt | Vault ist kein Git-Repo | `git -C $HOME\Documents\SecondBrain init` oder `setup.ps1 -SkipInstall` erneut ausführen |
| Codex fragt bei jeder Datei nach Erlaubnis | Sandbox auf „Nur lesen“ | in der App die Berechtigung auf Schreiben im Projekt stellen; CLI: `codex --sandbox workspace-write` |
| Skills werden nicht gefunden (`$start` unbekannt) | Codex nicht im Vault gestartet | Projekt/Ordner muss `SecondBrain` sein (darin liegt `.agents\skills`). In der CLI `/skills` prüfen |
| Cockpit zeigt Code statt Tabellen | Dataview nicht installiert/aktiv | 01, Schritt 3 |
| Daily hat keine Abschnitte | Vorlagen-Kernerweiterung aus | Einstellungen → Kernerweiterungen → „Vorlagen“ und „Tägliche Notizen“ einschalten |
| Plugin Gmail/Calendar fehlt | Rollout, Abo oder Region | Weg B in 02 |
| `/mcp` zeigt `google` nicht oder Zeitüberschreitung | `uvx` fehlt, erster Start zu langsam, Variablen fehlen | `uvx --version` testen; `startup_timeout_sec = 120`; nach `setx` alle Fenster und die App neu starten |
| Google: „Zugriff blockiert“ / „access_denied“ | eigene Adresse nicht als Testnutzer eingetragen | Google Auth Platform → Zielgruppe → Testnutzer |
| Google-Zugriff geht nach einer Woche nicht mehr | Testmodus: Anmeldung läuft nach 7 Tagen ab | neu anmelden oder App veröffentlichen (02, B6) |
| Aufgabe läuft nicht | PC aus oder Benutzer abgemeldet; Weck-Timer aus | `laeufe.log` prüfen; Aufgabenplanung → SecondBrain-Morgen → Verlauf; 03, Abschnitt D |
| `laeufe.log` zeigt FEHLER | Codex-Anmeldung abgelaufen, Netz weg, Limit erreicht | die `.txt`-Datei des Laufs lesen; interaktiv `codex` starten und neu anmelden |
| Codex hat etwas kaputt gemacht | – | Git: `git -C $HOME\Documents\SecondBrain log --oneline`, dann einzelne Datei zurückholen: `git -C … checkout <commit> -- "Pfad/Datei.md"`. Oder Codex fragen: „Mach die letzte Änderung an X rückgängig“ |
| Sync-Konflikte (Dateien mit „conflict“ im Namen) | zwei Sync-Methoden gleichzeitig oder gleichzeitiges Bearbeiten | nur eine Methode nutzen; Konfliktdatei vergleichen, dann archivieren |

## Wo nachsehen
- Codex-Konfiguration: `%USERPROFILE%\.codex\config.toml`
- Läufe der Zeitpläne: `SecondBrain\AI\Logs\Automatik\`
- Offizielle Doku: <https://developers.openai.com/codex> (Windows, MCP, Skills, Non-interactive mode)
