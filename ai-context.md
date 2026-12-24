# AI-Kontext-Index

Einstieg für Agenten: was das Projekt ist, wo es steht, wo was liegt. Details stehen in den verlinkten Dateien.

## Projekt in drei Sätzen

Bachelorarbeit (HTW Berlin, Angewandte Informatik) von Felix Heinrich, Betreuer Prof. Dr.-Ing. Hendrik Gärtner.
Vergleich von `scala.concurrent.Future`, Cats Effect `IO` und Kyo (`A < S`) nach Typsicherheit, Code-Umfang und
Kombinierbarkeit von Effekten. Kern: prüfen, ob Kyo das Monad-Transformer-Problem wirklich mit weniger Boilerplate löst als Cats Effect.

## Offizielle Daten

| | |
| --- | --- |
| Kandidat | Felix Heinrich, Matrikel-Nr. 593933 |
| Thema | Scala Effect-Systems im Vergleich: Futures, Cats Effect und Kyo nach Typsicherheit, Code-Umfang und Kombinierbarkeit von Effekten |
| Bearbeitungsbeginn | 14.12.2026 |
| **Abgabe** | **22.02.2027** (Montag, genau 10 Wochen) |
| Vorsitz und Erstgutachter | Prof. Dr.-Ing. Hendrik Gärtner |
| Zweitgutachter | Prof. Dr. Christian Herta (laut Exposé) |

## Aktueller Stand

- **Phase:** Woche 2 (Stand 2026-12-24 abends): Einarbeitung und Wertesystem. Noch kein Code für die Beispielanwendung.
- **Erledigt:** Scala-Basics, Cats Effect und Kyo eingearbeitet (Notizen in `notes/`). Wertesystem v0: Code-Umfang und Diff-Kennzahl (21.12.),
  Fehlerklassen-Taxonomie E1–E6 entschieden (24.12.): Testfall = Umgebungsfehler × Entwicklerfehler, vier Klassen („still falsch“ vorläufig),
  Flag-Set der Kyo-README für alle, Future mit Exception, CE mit `Throwable` und `EitherT`. Pilot (`test/taxonomy-pilot/`), Entwicklerfehler F1–F12
  (`notes/typical-error-kinds.md`, geprüft in `test/error-kinds-check/`). Rohtext Kap. 2, 4, 6 (Gliederung), 7 (Validität).
  Zusammenfassung zum Prüfen: [`orga/review-2026-12-24-taxonomy.md`](orga/review-2026-12-24-taxonomy.md).
- **Offen in der Taxonomie:** Einbauregel-Tabelle und Stufen der Umgebungsfehler, nach der Fachlogik (03.01.). Cognitive Dimensions fehlen ganz (ab 28.12.).
- **Mail an Prof** am 2026-12-21 verschickt, Antwort offen.
- **Als Nächstes:** siehe Kalender in [`todo.md`](todo.md) und [`orga/today.md`](orga/today.md).
- **Externer Review → Belegpflicht** (2026-12-22): jedes Muster mit offizieller Doku belegen, Abweichung vom Exposé, mit Prof zu klären.
- **Fragen an den Prof:** gesammelt in [`orga/supervisor-questions.md`](orga/supervisor-questions.md).
- Tagesprotokoll: [`log/`](log/) (`wocheN.md`)

## Wichtige Dateien

| Datei | Inhalt |
| --- | --- |
| [`src/expose/expose-scala-effect-systems.typ`](src/expose/expose-scala-effect-systems.typ) | Exposé als Text (statt PDF lesen). Forschungsfragen, Methodik, Zeitplan, Risiken |
| [`README.md`](README.md) | Überblick für Menschen |
| [`todo.md`](todo.md) | Offene Aufgaben und Wochenplan mit Daten |
| [`thesis/`](thesis/) | Text der Arbeit: eine `.typ`-Datei pro Kapitel, nummeriert (`01-introduction.typ` bis `08-conclusion.typ`) |
| [`thesis/references.bib`](thesis/references.bib) | Quellen, die in der Arbeit zitiert werden |
| [`thesis/candidates.bib`](thesis/candidates.bib) | Mögliche Quellen, noch nicht zitiert |
| [`method/evaluation-framework.md`](method/evaluation-framework.md) | Wertesystem: Code-Umfang, Diff-Kennzahl (weitere Metriken folgen) |
| [`method/expose-deviations.md`](method/expose-deviations.md) | Abweichungen vom Exposé, die in der Arbeit erwähnt werden müssen |
| [`orga/ai-usage.md`](orga/ai-usage.md) | KI-Protokoll, laufend pflegen (Regel in `CLAUDE.md`) |
| [`orga/supervisor-questions.md`](orga/supervisor-questions.md) | Offene Fragen für die nächste Fragerunde mit dem Prof |
| [`orga/plan-review.md`](orga/plan-review.md) | Review von Plan und Vorgehen, Lernquellen, Arbeitsweise |
| [`orga/today.md`](orga/today.md) | Tagesplan |
| [`log/`](log/) | Was an welchem Tag gemacht wurde (`wocheN.md`) |
| [`notes/kyo-intro.md`](notes/kyo-intro.md) | Kyo-Vortrag: `A < S`, Abort, Effect Widening, Unterschiede CE vs. Kyo |
| [`notes/cats-effect-intro.md`](notes/cats-effect-intro.md) | Ausführliche Notizen: IO vs. Future, Fibers, Resource, Thread-Pools (Vortrag ist CE2, CE3 markiert) |
| [`notes/cats-effect-tutorial.md`](notes/cats-effect-tutorial.md) | Kurznotizen zum CE-Tutorial |
| [`notes/effect-systems-overview.md`](notes/effect-systems-overview.md) | Erste Gegenüberstellung der drei Ansätze, FP-Videos |
| [`notes/scala.md`](notes/scala.md) | Scala-Grundlagen |
| [`notes/typical-error-kinds.md`](notes/typical-error-kinds.md) | Recherche typischer Entwicklerfehler (F1–F12) mit Quellen, Beleg für „typisch“ (E1), Flags (E3) |
| `test/` | Prototypen, siehe unten |

`#relevant` in den Notizen markiert Beobachtungen, die direkt in den Vergleich eingehen sollen.

## Prototypen in `test/`

| Ordner | Was | Scala / Version |
| --- | --- | --- |
| `hello-world/` | Scala-CLI-Spielwiese (Klassen, Skripte) | Scala 3 |
| `sbt-hello/` | Minimales sbt-Projekt | |
| `quick-start/` | Cats Effect Getting Started | 2.13, CE 3.5.3 |
| `cats-effect-tutorial-series-3.x/` | Offizielles CE-Tutorial (CopyFile, Producer/Consumer) | 2.13, CE 3.5.2 |
| `taxonomy-pilot/` | Pilot Fehlerklassen-Taxonomie: Szenarien ex1–ex4 je Future, CE und Kyo, ex3b mit `EitherT`, Flag-Test (`-Wall`) in den Kommentaren, ein Package pro Datei | Scala 3.10.1, Kyo 1.0.0-RC7, CE 3.7.1 |
| `error-kinds-check/` | je Entwicklerfehler (F1–F11) ein Programm pro Bibliothek, Aktualitätsprüfung | wie oben |
| `flag-matrix.sh` | kompiliert Pilot und Prüfprogramme mit 6 Flag-Einstellungen (Sensitivitätsanalyse E3) | |
| `munit-compile-errors-check/` | zeigt, dass munit `compileErrors` die Flag-Fehler nicht sieht (E5) | munit 1.3.7 |
| `program-boundary-check/` | unbehandelter Fehler am Programmrand: `KyoApp` vs. `.eval` vs. `IOApp` | wie oben |

Für die Arbeit selbst gilt Scala 3, weil Kyo nur Scala 3 unterstützt.

## Feste Eckdaten aus dem Exposé

- **Fünf Ausbaustufen:** 1 Sequenz · 2 Fehlerbehandlung · 3 Parallel · 4 Timeout/Abbruch · 5 Ressourcen
- **Beispielanwendung:** HTTP-Dienst + PostgreSQL (Docker Compose, gepinntes Image, `orders`-Schema, Reset per Migrationsskript).
  Stufe 5 zweimal gemessen: einfacher identischer DB-Zugriff + jeweils übliche Bibliothek (doobie/skunk vs. Kyo-SQL).
- **Metriken:** LOC (`scalafmt` + `cloc`) · Fehlerklassen-Taxonomie (compile-time / runtime mit Typ-Hinweis / runtime ohne) ·
  Diff-/Boilerplate-Kennzahl zwischen Stufen (Fokus 2→3) · Cognitive-Dimensions-Rubrik (Green & Petre 1996, Clarke 2005)
- **Bias-Gegenmaßnahmen:** Kriterien vor Implementierung fixieren · externer Scala-Review vor finaler Messung (vorerst ersetzt durch Belegpflicht, s. o.) · Validitätsabschnitt nach Wohlin 2012
- **Nicht verwendet:** McCabe-Komplexität (ungeeignet für funktionalen Code)
- **Optional:** Resource-Safety-Test mit Toxiproxy (harter DB-Abbruch), nur CE vs. Kyo
- **Abgrenzung:** VirtusLab-Serie „Comparing effect systems in Scala" (Web-Crawler, 6 Ansätze, nur Prosa).
  Eigene `cloc`-Analyse dort: Kyo-Variante nicht die kürzeste.
- **Zeitplan (10 Wochen):** W1–2 Grundlagen + Wertesystem + Setup + Review-Person · W3–6 Implementierung · W7 Review · W8 Messung · W9–10 Schreiben.
  Mit Kalenderdaten in `todo.md`, vollständiger Entwurf bis 2027-02-14

## Versionen (Stand 2026-12-17, per GitHub-Releases geprüft)

- Kyo: `1.0.0-RC7` (2026-09-28), nur Scala 3. Fest pinnen, Updates nur nach Rückfrage.
- Cats Effect: `3.7.1` (2026-08-23)
