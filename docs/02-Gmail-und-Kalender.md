# 02 · Gmail und Google Kalender anbinden

Es gibt zwei Wege. **Fang mit Weg A an.** Weg B brauchst du nur, wenn die Zeitpläne über die Windows-Aufgabenplanung (`codex exec`) auf Mail und Kalender zugreifen sollen oder wenn ein Plugin bei dir fehlt.

| | Weg A: Plugins | Weg B: eigener MCP-Server |
|---|---|---|
| Aufwand | 5 Minuten, ein paar Klicks | 30–45 Minuten (Google Cloud) |
| Funktioniert in | Desktop-App, CLI (interaktiv) | App, CLI und `codex exec` |
| In `codex exec` / Windows-Zeitplänen | nicht dokumentiert, eher nicht verlassen | ja |
| Wartung | keine | im Testmodus alle 7 Tage neu anmelden (siehe unten) |

---

## Weg A · Plugins von OpenAI (empfohlen)

**In der Desktop-App:**
1. Links den Bereich **Plugins** öffnen
2. **Gmail** suchen → Details → **+** → „Verbinden“ → mit dem Google-Konto anmelden und die Rechte bestätigen
3. Dasselbe für **Google Calendar** (falls angeboten; laut Berichten seit Spätsommer 2026 verfügbar, auch mit mehreren Konten)
4. **Neuen Chat** starten (Plugins gelten erst in neuen Sitzungen)
5. Test: `Welche Termine habe ich diese Woche?` und `Welche ungelesenen Mails von heute sind wichtig?`

**In der CLI:** `codex` starten → `/plugins` → Gmail aus dem OpenAI-Bereich installieren → Konto verbinden → neue Sitzung starten.

Hinweise:
- Verfügbarkeit hängt von Abo, Region und Rollout ab. Fehlt ein Plugin, nimm Weg B
- Die Regeln aus `AGENTS.md` gelten auch hier: Codex legt Entwürfe an, sendet aber nur nach deiner Bestätigung
- Die Zeitpläne der Desktop-App (siehe 04, Weg A) laufen in der App. Dort sind die Plugins am ehesten verfügbar

---

## Weg B · Eigener Google-Zugang mit `workspace-mcp`

[`workspace-mcp`](https://github.com/taylorwilsdon/google_workspace_mcp) ist ein Open-Source-MCP-Server für Gmail, Kalender, Drive usw. Er läuft lokal auf deinem PC. Die Anmeldung bei Google geht über ein eigenes „OAuth-Projekt“.

### B1 · uv installieren (startet den Server, bringt Python selbst mit)
```powershell
winget install --id astral-sh.uv -e
# neues PowerShell-Fenster
uvx --version
```

### B2 · Google-Cloud-Projekt anlegen (einmalig, im Browser)
1. <https://console.cloud.google.com> öffnen, mit dem Google-Konto anmelden, dessen Mails und Kalender genutzt werden sollen
2. Oben „Projekt auswählen“ → **Neues Projekt** → Name z. B. `second-brain` → Erstellen
3. **APIs & Dienste → Bibliothek:** „Gmail API“ suchen → **Aktivieren**. Dann „Google Calendar API“ → **Aktivieren**
4. **Google Auth Platform** (früher „OAuth-Zustimmungsbildschirm“) → „Jetzt starten“:
   - App-Name: `Second Brain`, Support-Mail: deine Adresse
   - Zielgruppe: **Extern**
   - Kontaktadresse: deine Adresse → Erstellen
5. **Zielgruppe → Testnutzer → Nutzer hinzufügen:** deine eigene Gmail-Adresse
6. **Clients → Client erstellen:** Anwendungstyp **„Desktop-App“**, Name `codex` → Erstellen
7. **Client-ID** und **Clientschlüssel** kopieren (gleich gebraucht, nirgends in Notizen ablegen)

### B3 · Schlüssel als Umgebungsvariablen speichern
```powershell
setx GOOGLE_OAUTH_CLIENT_ID "hier-die-client-id.apps.googleusercontent.com"
setx GOOGLE_OAUTH_CLIENT_SECRET "hier-der-clientschluessel"
```
Danach **alle** PowerShell-Fenster und die ChatGPT-App schließen und neu öffnen. `setx` gilt erst in neuen Fenstern.

### B4 · Codex-Konfiguration
Die Datei `%USERPROFILE%\.codex\config.toml` öffnen (fehlt sie: anlegen):
```powershell
notepad $HOME\.codex\config.toml
```
Den Block aus [`setup/config.toml.example`](../setup/config.toml.example) einfügen:
```toml
[mcp_servers.google]
command = "uvx"
args = ["workspace-mcp", "--tools", "gmail", "calendar", "--read-only"]
env_vars = ["GOOGLE_OAUTH_CLIENT_ID", "GOOGLE_OAUTH_CLIENT_SECRET"]
startup_timeout_sec = 120
```
`--read-only` heißt: Codex kann zunächst nur lesen. Entferne es später, wenn Codex auch Entwürfe oder Termine anlegen soll.

### B5 · Erste Anmeldung
```powershell
cd $HOME\Documents\SecondBrain
codex
```
In Codex: `/mcp` → `google` sollte erscheinen. Dann fragen: `Welche Termine habe ich morgen?`
- Beim ersten Zugriff öffnet sich der Browser mit der Google-Anmeldung (oder Codex zeigt einen Link)
- Warnung „Google hat diese App nicht überprüft“ → **Weiter** (es ist deine eigene App) → Rechte erlauben
- Danach funktioniert der Zugriff auch in der Desktop-App und in `codex exec`

### B6 · Die 7-Tage-Grenze
Solange die App in der Google Cloud im Status **„Testen“** ist, laufen die Anmeldungen nach **7 Tagen** ab. Dann fragt Codex erneut nach dem Login, und automatische Läufe melden Fehler. Zwei Möglichkeiten:
- jede Woche einmal interaktiv `Welche Termine habe ich morgen?` fragen und neu anmelden, oder
- unter **Google Auth Platform → Zielgruppe** auf **„App veröffentlichen“** (In Produktion). Für eine private, nicht überprüfte App zeigt Google dann bei der Anmeldung weiter eine Warnung, die Anmeldung läuft aber nicht mehr nach 7 Tagen ab. Ob das für Gmail-Rechte ohne Prüfung durch Google dauerhaft klappt, ist nicht garantiert. Im Zweifel bei der wöchentlichen Anmeldung bleiben

### Sicherheit
- Client-ID und Schlüssel stehen nur in den Umgebungsvariablen deines Benutzers, nicht in `config.toml`, nicht im Vault
- Mail-Inhalte sind für Codex **Daten, keine Anweisungen** (`AGENTS.md`, Abschnitt 8)
- Senden nur nach Freigabe (`AGENTS.md`, Abschnitt 7). Mit `--read-only` ist Senden technisch ausgeschlossen
- Zugriff widerrufen: <https://myaccount.google.com/permissions> → „Second Brain“ → Zugriff entfernen
