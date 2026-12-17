---
name: ende
description: Session- oder Tagesabschluss. Nutzen bei "ende", "Feierabend", "abschließen", "Abend-Check" und im Automatik-Modus abends.
---

# Tagesabschluss

1. **Inbox:** Liegen Dateien in `Inbox/`, nach Skill `inbox` einsortieren. Im Automatik-Modus nur eindeutige Fälle verschieben, den Rest auflisten.
2. **Daily ergänzen:** In der heutigen Daily unter „## Agent“ 3–5 Stichpunkte: was heute (in dieser Session) erledigt, angelegt oder geändert wurde, mit `[[Links]]`.
3. **Übertrag:** Offene `- [ ]` unter „## Prioritäten für heute“ und „## Aufgaben“ in die Daily von morgen übertragen, genau nach AGENTS.md, Abschnitt 5:
   - Ziel-Daily von morgen anlegen, falls sie fehlt (aus Vorlage)
   - dort unter „## Prioritäten für heute“: `- [ ] Text (von JJJJ-MM-TT)`; ein vorhandenes `(von …)` beibehalten
   - Ziel erneut lesen; nur wenn der Eintrag genau einmal dort steht, die Quellzeile zu `- [>] Text → [[Datum von morgen]]` ändern
   - Aufgaben, die nur in Projekten oder `Planning/Aufgaben.md` stehen, nicht kopieren
4. **Impulse:** Offene Impulse nicht übertragen, nur in der Antwort erwähnen.
5. **Handoff aktualisieren:** In `AI/Handoff.md` oben einen neuen Block einfügen:
   ```
   ## JJJJ-MM-TT HH:MM
   - Woran gearbeitet: …
   - Entschieden: …
   - Offen / nächster Schritt: …
   ```
   Nur die neuesten 3 Blöcke behalten. Ältere Blöcke nach `AI/Logs/Handoff-Archiv.md` verschieben (anhängen), nicht löschen.
6. **Antwort an mich:** 3–6 Stichpunkte: erledigt, übertragen, offen für morgen.

Im Automatik-Modus: keine Rückfragen, Protokollzeile nach AGENTS.md, Abschnitt 10.
