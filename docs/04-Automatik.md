# 04 · Automatische Routinen

Drei Routinen sind vorbereitet:

| Routine | Standardzeit | Skill | Ergebnis |
|---|---|---|---|
| Morgen | täglich 07:00 | `$start` | Daily mit Terminen, Prioritäten, offenen Punkten |
| Abend | täglich 21:30 | `$ende` | Daily ergänzt, Offenes auf morgen übertragen, Handoff aktuell |
| Woche | sonntags 18:00 | `$rueckblick` | Rückblick in `Reviews/` inkl. Aufräum-Liste |

Im **Automatik-Modus** (`AGENTS.md`, Abschnitt 10) stellt Codex keine Rückfragen und sendet nichts. Jeden Lauf hält er in `AI/Logs/Automatik/protokoll.md` fest.

**Starte mit einer Routine** (Morgen). Läuft sie eine Woche sauber, kommen die anderen dazu.

---

## Weg A · Zeitpläne in der ChatGPT-Desktop-App (einfach)
1. In der App links **Scheduled** (Zeitpläne) öffnen → neue Aufgabe
2. Projekt: `Dokumente\SecondBrain`
3. Zeitplan: täglich 07:00
4. Auftrag:
   ```
   Automatik-Modus (AGENTS.md, Abschnitt 10). Führe den Skill $start aus. Schreibe alles in die heutige Daily. Keine Rückfragen, nichts senden.
   ```
5. Für Abend und Woche analog mit `$ende` bzw. `$rueckblick`

Vorteile: kein Skript, Plugins (Gmail/Kalender aus Weg A in 02) sind am ehesten verfügbar, die Ergebnisse siehst du in der App.
Nachteil: **Die App muss laufen und der PC an sein.** Ist die App geschlossen, fällt der Lauf aus.

---

## Weg B · Windows-Aufgabenplanung + `codex exec` (zuverlässiger)
Läuft auch, wenn die App zu ist. Voraussetzungen: Codex CLI installiert und einmal angemeldet (01, Schritt 5). Für Mail und Kalender brauchst du **Weg B aus 02** (MCP), weil Plugins in `codex exec` nicht dokumentiert sind.

### Einrichten
Im Ordner des Starter-Repos:
```powershell
powershell -ExecutionPolicy Bypass -File .\setup\register-tasks.ps1
```
Andere Zeiten:
```powershell
powershell -ExecutionPolicy Bypass -File .\setup\register-tasks.ps1 -Morgen 06:30 -Abend 22:00 -Woche 17:00
```
Das Skript kopiert `run-routine.ps1` nach `SecondBrain\.automatik\` und legt drei Aufgaben `SecondBrain-Morgen`, `SecondBrain-Abend` und `SecondBrain-Woche` in der Aufgabenplanung an:
- läuft unter deinem Benutzer, solange du angemeldet bist (Sperrbildschirm ist ok)
- holt verpasste Läufe nach, wenn der PC aus war
- darf den PC aus dem Energiesparmodus wecken (falls Weck-Timer erlaubt sind)
- bricht nach 30 Minuten ab

### Testen
```powershell
Start-ScheduledTask -TaskName 'SecondBrain-Morgen'
# 1–3 Minuten warten
Get-Content "$HOME\Documents\SecondBrain\AI\Logs\Automatik\laeufe.log" -Tail 5
```
- `laeufe.log`: eine Zeile pro Lauf mit `ok` oder `FEHLER`
- `JJJJ-MM-TT_morgen.txt`: vollständige Ausgabe von Codex
- `protokoll.md`: die Zeile, die Codex selbst schreibt

Direkt ohne Aufgabenplanung testen:
```powershell
powershell -ExecutionPolicy Bypass -File .\setup\run-routine.ps1 -Routine morgen
```

### Anzeigen, ändern, entfernen
- Anzeigen: `taskschd.msc` → Aufgabenplanungsbibliothek → Einträge **SecondBrain-…**
- Zeiten ändern: `register-tasks.ps1` erneut mit neuen Zeiten ausführen
- Alles entfernen:
  ```powershell
  powershell -ExecutionPolicy Bypass -File .\setup\register-tasks.ps1 -Remove
  ```

### Was `run-routine.ps1` genau macht
```powershell
cd <Vault>
codex exec --sandbox workspace-write "Automatik-Modus ... Führe den Skill $start aus ..."
```
`--sandbox workspace-write` erlaubt Schreiben nur im Vault. Der Vault ist ein Git-Repo, deshalb ist kein `--skip-git-repo-check` nötig. Codex nutzt die gespeicherte Anmeldung der CLI.

---

## Eigene Routinen
1. Skill anlegen: `SecondBrain\.agents\skills\<name>\SKILL.md` mit `name`, `description` und Schritten (Vorbild: die vorhandenen Skills). Am schnellsten: Codex fragen: `Leg einen Skill an, der jeden Freitag …`
2. Weg A: neuen Zeitplan in der App. Weg B: in `run-routine.ps1` unter `$prompts` einen Eintrag ergänzen, `ValidateSet` erweitern und in `register-tasks.ps1` eine `Add-Routine`-Zeile hinzufügen

## Regeln, die sich bewährt haben
- Jeder Lauf hinterlässt eine Spur (Log). Ohne Spur gilt er als nicht gelaufen
- Automatik sendet nie selbst Mails an andere. Ergebnisse landen in der Daily
- Einmal pro Woche `laeufe.log` überfliegen. Abgelaufene Anmeldungen (Google, ChatGPT) sind die häufigste Ursache für stille Ausfälle
