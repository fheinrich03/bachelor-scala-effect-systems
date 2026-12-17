# Todo

Stand: 2026-12-17 (Woche 1). Zeitplan laut Exposé: Wochen 1–2 = Grundlagen, Wertesystem fixieren, Setup, Review-Person.

## 1. Kennenlernen (Rest Woche 1, je ca. ½ Tag)

Ziel: Grundbegriffe so weit verstehen, dass die fünf Ausbaustufen pro Bibliothek grob vorstellbar sind.
Alle Prototypen in **Scala 3** (Kyo gibt es nur für Scala 3), Versionen fest pinnen.

- [ ] **Cats Effect:** Tutorial fertig durcharbeiten (https://typelevel.org/cats-effect/docs/tutorial, Code in `test/cats-effect-tutorial-series-3.x/`)
- [ ] **Cats Effect:** Mini-Programm in Scala 3 (`test/cats-effect-hello/`), aktuelle Version 3.7.1 statt 3.5.x
- [ ] **Kyo:** Getting Started lesen: [Kyo README](https://github.com/getkyo/kyo), danach [`kyo-core/README.md`](https://github.com/getkyo/kyo/blob/main/kyo-core/README.md) (`A < S`, `Sync`, `Async`, `Abort`, `Scope`, `KyoApp`)
- [ ] **Kyo:** Mini-Programm (`test/kyo-hello/`), Version `1.0.0-RC7` pinnen (neueste Release, 2026-09-28)
- [ ] **Mini-Vergleich:** für jede der drei Varianten ein paar Zeilen pro Ausbaustufe ausprobieren. Kein fertiger Code, nur ein Gefühl dafür, wo es hakt:
  1. Sequenz (`for`-Comprehension)
  2. Fehler (`Either` + Effekt: `EitherT` in CE vs. `Abort[E]` in Kyo)
  3. Parallel (`parTupled` vs. `Async.zip`)
  4. Timeout
  5. Ressource (`Resource` vs. `Scope`)
- [ ] Notizen je Bibliothek: `notes/kyo-intro.md`, Auffälligkeiten mit `#relevant` markieren (wie in `cats-effect-intro.md`)

## 2. Wertesystem entwerfen (Anfang Woche 2)

Datei: `notes/evaluation-framework.md`. Muss laut Exposé **vor** Implementierungsbeginn fixiert sein (Pre-Registration-light).

- [ ] **Code-Umfang:** Was wird gezählt (nur Fachlogik? Imports? Tests?), Tool (`cloc` nach `scalafmt`), `.scalafmt.conf` festschreiben
- [ ] **Typsicherheit:** Fehlerklassen-Taxonomie (compile-time / runtime mit Typ-Hinweis / runtime ohne Hinweis) mit konkreten Beispielen aus dem Mini-Vergleich, Liste erwarteter Fehler (Verbindungsabbruch, Serialisierung, nicht gefunden, Nebenläufigkeitskonflikt, Timeout)
- [ ] **Kombinierbarkeit:** Diff-Kennzahl genau definieren (z. B. hinzugefügte + geänderte Zeilen zwischen Stufe n und n+1, per `git diff --numstat`)
- [ ] **Cognitive Dimensions:** Green & Petre 1996 und Clarke 2005 (S. 131f.) lesen, Dimensionen auswählen, Skala und Bewertungsfragen festlegen
- [ ] Fachlogik der Beispielanwendung skizzieren: Endpunkte, `orders`-Schema, was genau jede Stufe hinzufügt

## 3. Mail an Prof. Gärtner

- [ ] Stand kurz: Einarbeitung Scala / Cats Effect / Kyo, Entwurf Wertesystem (als Anhang oder Link)
- [ ] Feedback-Fragen: passt die Metrik-Definition? Reicht die Cognitive-Dimensions-Auswahl? Formalitäten (Anmeldung, offizieller Bearbeitungsbeginn)?

## 4. Restliche Punkte Woche 1–2 (Exposé)

- [ ] Externe Review-Person (Scala-erfahren) anfragen und bestätigen
- [ ] Related Work: VirtusLab-Serie „Comparing effect systems in Scala" Teil 1–3 lesen, Notizen in `notes/`
- [ ] Setup: Docker Compose mit gepinntem PostgreSQL-Image, Migrationsskript für `orders`, sbt-Multiprojekt mit drei Varianten (`futures`, `cats-effect`, `kyo`)

## Repo-Aufräumen

- [ ] `.gitignore`, `todo.md`, `ai-context.md` und die Umstrukturierung committen
