# CLAUDE.md

Bachelorarbeit: Vergleich der Scala Effect-Systems Futures, Cats Effect und Kyo
nach Typsicherheit, Code-Umfang und Kombinierbarkeit von Effekten. Exposé: `src/expose/expose-scala-effect-systems.pdf`.
Bearbeitung: 14.12.2026 bis **22.02.2027** (Abgabe).
Überblick (Forschungsfrage, Ausbaustufen, Metriken): `README.md`.
Index mit Stand und wichtigsten Dateien: @ai-context.md (bei Änderungen am Stand mitpflegen).

## Wichtig fürs Implementieren

- Fachlogik in allen drei Varianten (Futures, Cats Effect, Kyo) identisch halten, sonst sind die Metriken nicht vergleichbar.
- Kyo ist Release Candidate: Version fest pinnen, keine Updates ohne Rückfrage.
- Future dient als Nullpunkt. Fehlende Cancellation wird nicht bewertet.
- Code mit scalafmt formatieren, bevor Zeilen gezählt werden.

## Ordner

- `log/`: Wöchentliches Arbeitsprotokoll (`wocheN.md`), pro Tag ein Abschnitt. Schreibt Felix, nur auf Bitte ergänzen.
- `notes/`: Recherche, Erkenntnisse, Erfahrungen. Ergänzen auf Bitte, Quellen immer mit Link oder Literaturangabe.
- `test/`: Prototyp-Setups (z. B. kleine sbt-Projekte pro Bibliothek). Hier darf frei experimentiert werden.
- `thesis/`: Text der Arbeit in Typst, ein Ordner pro Kapitel. Den Text schreibt Felix, nur auf Bitte ergänzen.
  `references.bib` = in der Arbeit zitiert, `candidates.bib` = mögliche Quellen. Beim ersten Zitat den Eintrag verschieben. Neue Quellen vorher prüfen.
- `src/`: Quellen (eigene Dokumente, Literatur). **Nicht bearbeiten, umbenennen oder löschen.** Nur lesen.

## Konventionen

- Prosa Deutsch, Code und Dateinamen Englisch.
- Aussagen über Bibliotheken (API, Verhalten, Versionen) gegen offizielle Doku oder Quellcode prüfen, nicht aus dem Gedächtnis.
