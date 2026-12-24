# Fragen für die nächste Fragerunde mit Prof. Gärtner

Sammelstelle für alles, was mit dem Betreuer zu klären ist. Nächste Fragerunde: Termin Anfang Januar (Datum offen).
Geklärte Fragen mit Datum und Antwort nach unten unter „Geklärt“ verschieben, Entscheidung in die betroffene Datei übernehmen.

## Offen

- [ ] **Belegpflicht statt externem Review:** Im Exposé ist ein Review durch eine unabhängige, Scala-erfahrene Person vorgesehen.
  Ich kenne niemanden und belege stattdessen jedes Muster mit offizieller Doku in der gepinnten Version
  (Entscheidung 2026-12-22, `method/evaluation-framework.md` Abschnitt 3). Was halten Sie davon?
  Falls Sie doch einen Review wollen: Kennen Sie jemanden, den ich fragen könnte (Zeitraum 25.–31.01.2027)?
- [ ] **Getypte Fehler:** Müssen Fehler getypt sein? Nur dann braucht Cats Effect `EitherT`. Vorschlag: CE in Stufe 2 und 3
  zweimal messen, mit `Throwable` und mit `EitherT` (`method/evaluation-framework.md` Abschnitt 5.1).
  Stand 2026-12-24: vorerst entschieden, beide Varianten zu bauen (E6), Zeitgrenze Ende Woche 5. Prof fragen, ob das so passt.
- [ ] **Wertesystem v0/v1:** Metrik-Definitionen (Code-Umfang, Diff-Kennzahl, Taxonomie) vor dem Fixieren durchsprechen.
  Aus dem Pilot (2026-12-24, `thesis/04-methodology.typ` Abschnitt Pilot): vierte Fehlerklasse „still falsch“ (kein Absturz, falsches Ergebnis),
  Abweichung vom Exposé (`method/expose-deviations.md` Abschnitt 2). Ist das so in Ordnung?
  Außerdem: Das Ergebnis der Taxonomie hängt vom gewählten Muster ab (`Either` im `IO` vs. `EitherT`), Typsicherheit und Code-Umfang sind
  nicht unabhängig. Ausgangshypothese: Kyo bietet mehr Typsicherheit und weniger Raum für Fehler des Entwicklers bei weniger Code.
  Neu (2026-12-24): Liste der Umgebungsfehler aus dem Exposé präzisiert und um Constraint-Verletzung und erschöpften Pool erweitert
  (`method/expose-deviations.md` Abschnitt 3). Passt das?
- [ ] **Englische Fachbegriffe und Glossar:** Text auf Deutsch, Fachbegriffe auf Englisch ohne Übersetzung
  (z. B. _trapped error_, _forbidden error_), erklärt im Glossar (`thesis/glossary.typ`). Laut Richtlinie 2.3 ist ein Glossar
  optional und mit den Gutachtern abzustimmen. Ist das so in Ordnung? Glossar gemeinsam durchgehen (Auswahl der Begriffe, Umfang).
- [ ] **Begriff „Typsicherheit“ und Titel:** Bei Cardelli heißt _type safety_ nur „keine untrapped errors“. Das erfüllen auf der JVM alle drei Varianten.
  Die Arbeit meint mit Typsicherheit, welche Fehlerfälle der Typ ankündigt oder erzwingt (näher an _type soundness_).
  Reicht es, das im Text ausdrücklich so zu definieren, oder sollte der Titel geändert werden?
  Falls ja: Ist eine Titeländerung nach der Anmeldung möglich, und wie läuft das formal ab (Frist, Antrag)?
  Endgültige Prüfung des Titels: Woche 8 (`todo.md`).

## Geklärt

(noch nichts)
