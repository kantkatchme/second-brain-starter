---
date: 2026-12-17
tags: [startseite]
type: resource
status: aktiv
---
# 🧭 Cockpit

> Startseite des Second Brains. Die Listen unten brauchen das Community-Plugin **Dataview**.

**Schnellzugriff:** Tagesnotiz über das Kalender-Symbol links (Kernerweiterung „Tägliche Notizen“) · [[Aufgaben]] · [[Handoff]] · [[Vorlieben]]

## Aktive Projekte
```dataview
TABLE status, date AS "seit"
FROM "Projects"
WHERE type = "projekt" AND status = "aktiv"
SORT file.mtime DESC
```

## Offene Aufgaben (Planung und Projekte)
```dataview
TASK
FROM "Planning" OR "Projects"
WHERE !completed
GROUP BY file.link
```

## Letzte Tage
```dataview
LIST
FROM "Daily"
SORT file.name DESC
LIMIT 7
```

## Inbox
```dataview
LIST
FROM "Inbox"
```
