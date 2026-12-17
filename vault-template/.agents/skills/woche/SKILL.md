---
name: woche
description: Wochenplan Montag bis Sonntag aus Kalender, Fristen und Aufgaben. Nutzen bei "woche", "Wochenplan", "was steht diese Woche an", "plan meine Woche".
---

# Wochenplan

1. **Zeitraum:** aktuelle Woche (Mo–So). Ist heute Samstag oder Sonntag: die kommende Woche.
2. **Quellen sammeln:**
   - Kalender (falls verbunden): alle Termine im Zeitraum
   - `Planning/Aufgaben.md` und aktive Projekte (`status: aktiv`): offene Aufgaben, Fristen
   - offene Punkte der letzten Daily
   - `AI/Vorlieben.md` (z. B. feste Zeiten, Sport, Arbeit)
3. **Plan bauen:** pro Tag eine Zeile mit festen Terminen, dann 1–3 Fokusaufgaben. Große Aufgaben auf mehrere Tage verteilen, Puffer lassen, Fristen markieren (⚠️).
4. **Ablegen:** `Planning/Woche JJJJ-KW.md` mit Frontmatter (`type: log`, `status: aktiv`). Aufgaben dort nur verlinken, nicht als zweite Checkbox kopieren.
5. **Antwort an mich:** die Tabelle Mo–So und die drei wichtigsten Punkte der Woche. Fragen nur, wenn zwei Termine kollidieren.
