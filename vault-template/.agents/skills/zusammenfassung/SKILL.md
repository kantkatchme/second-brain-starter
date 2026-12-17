---
name: zusammenfassung
description: Aus Material (PDF, Fotos von Notizen, Webseiten, Text) eine Zusammenfassung oder einen Lernzettel bauen. Nutzen bei "fass zusammen", "Lernzettel", "Zusammenfassung", "mach mir eine Übersicht".
---

# Zusammenfassung / Lernzettel

1. **Material klären:** Dateien im Vault, angehängte Dateien oder ein Link. Fehlt das Thema oder der Zweck (Prüfung, Überblick, Entscheidung), einmal fragen.
2. **Lesen:** alles vollständig erfassen; bei Fotos Handschrift sorgfältig lesen und unsichere Stellen mit `(?)` markieren.
3. **Aufbau:**
   - Kernaussagen in 5–10 Stichpunkten
   - Begriffe mit kurzer Erklärung (Tabelle)
   - Zusammenhänge oder Ablauf (Liste oder einfaches Schema)
   - bei Lernstoff: 5 Prüfungsfragen mit Lösungen am Ende
   - Quellen (Dateien als `[[Link]]`, Webseiten als URL)
4. **Ablegen:** neben dem Material oder im passenden Ordner unter `Areas/` bzw. `Projects/`, Dateiname `Zusammenfassung <Thema>.md`, Frontmatter mit `type: resource`.
5. **Optional PDF:** Wenn ich ein PDF möchte und `pandoc` installiert ist: `pandoc "<datei>.md" -o "<datei>.pdf"`. Sonst sagen, dass ich es in Obsidian über „Als PDF exportieren“ erzeugen kann.
6. **Antwort an mich:** Link zur Datei und die 3 wichtigsten Punkte.

Fakten, die nicht im Material stehen, kennzeichnen und mit Quelle belegen.
