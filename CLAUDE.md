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
- `notes/`: Lernnotizen zu Scala, Cats Effect, Kyo (Recherche, Erkenntnisse). Ergänzen auf Bitte, Quellen immer mit Link oder Literaturangabe.
  Bilder in `notes/images/` (Obsidian-Anhangsordner).
- `method/`: Wertesystem und Messmethodik (`evaluation-framework.md`, später Taxonomie, Rubrik, Pilot), Abweichungen vom Exposé (`expose-deviations.md`). Wird vor der Implementierung fixiert und getaggt.
- `orga/`: Organisation: KI-Protokoll, Fragen an den Betreuer, Plan-Review, Tagesplan (`today.md`), Mails an Betreuer (`mail/YYYY-MM-DD_<name>.md`).
- `test/`: Prototyp-Setups (z. B. kleine sbt-Projekte pro Bibliothek). Hier darf frei experimentiert werden.
- `thesis/`: Text der Arbeit in Typst, eine Datei pro Kapitel mit Nummer (`02-fundamentals.typ`). Wird ein Kapitel zu lang, mit demselben Präfix aufteilen (`02-fundamentals-scala.typ`). Den Text schreibt Felix, nur auf Bitte ergänzen.
  `references.bib` = in der Arbeit zitiert, `candidates.bib` = mögliche Quellen. Beim ersten Zitat den Eintrag verschieben. Neue Quellen vorher prüfen.
- `src/`: Quellen (eigene Dokumente, Literatur). **Nicht bearbeiten, umbenennen oder löschen.** Nur lesen.

## KI-Protokoll (Pflicht)

Das KI-Verzeichnis ist Pflichtteil der Arbeit. Deshalb `orga/ai-usage.md` immer laufend halten:
Jede Session, in der ein KI-Werkzeug an der Arbeit mitwirkt, trägt sich **in derselben Session** dort ein
(Datum, Werkzeug mit Modell, wofür, Teil der Arbeit). Nie gesammelt oder später nachtragen.

## Fragen an den Betreuer

Alles, was mit Prof. Gärtner zu klären ist, kommt sofort in `orga/supervisor-questions.md` (Abschnitt „Offen“),
mit Verweis auf die betroffene Datei. Nicht nur in `todo.md` oder in Notizen vermerken.
Nach der Fragerunde Antworten mit Datum unter „Geklärt“ eintragen und in die betroffenen Dateien übernehmen.

## Abweichungen vom Exposé

Jede Entscheidung, die vom Exposé abweicht, sofort in `method/expose-deviations.md` eintragen:
was das Exposé sagt, was stattdessen gilt, Grund, Status (gilt / vorläufig / entfällt) und wo es in der Arbeit erwähnt werden muss.

## Konventionen

- Prosa Deutsch, Code und Dateinamen Englisch.
- Text der Arbeit: auf Deutsch, Fachbegriffe auf Englisch ohne Übersetzung, einmal mit Quelle definieren und ins Glossar (`thesis/glossary.typ`) aufnehmen, kursiv nur bei der Definition.
  Allgemein bekannte Begriffe (Compiler, Runtime, Compile-Time, Exception) brauchen weder Definition noch Glossar.
- Aussagen über Bibliotheken (API, Verhalten, Versionen) gegen offizielle Doku oder Quellcode prüfen, nicht aus dem Gedächtnis.
