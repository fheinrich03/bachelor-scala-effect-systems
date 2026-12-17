# AI-Kontext-Index

Einstieg für Agenten: was das Projekt ist, wo es steht, wo was liegt. Details stehen in den verlinkten Dateien.

## Projekt in drei Sätzen

Bachelorarbeit (HTW Berlin, Angewandte Informatik) von Felix Heinrich, Betreuer Prof. Dr.-Ing. Hendrik Gärtner.
Vergleich von `scala.concurrent.Future`, Cats Effect `IO` und Kyo (`A < S`) nach Typsicherheit, Code-Umfang und
Kombinierbarkeit von Effekten. Kern: prüfen, ob Kyo das Monad-Transformer-Problem wirklich mit weniger Boilerplate löst als Cats Effect.

## Aktueller Stand

- **Phase:** Woche 1 (ab 2026-12-14): Einarbeitung Scala, Cats Effect, Kyo. Noch kein Code für die Beispielanwendung.
- **Erledigt:** Scala-Basics, sbt, Cats Effect Getting Started + Vortrag (Notizen in `notes/cats-effect-intro.md`), CE-Tutorial begonnen.
- **Als Nächstes:** siehe [`todo.md`](todo.md): Kyo kennenlernen, Wertesystem (Metriken, Taxonomie, Rubrik) entwerfen, Mail an Prof.
- Tagesprotokoll: [`log/`](log/) (`wocheN.md`)

## Wichtige Dateien

| Datei | Inhalt |
| --- | --- |
| [`src/expose/expose-scala-effect-systems.typ`](src/expose/expose-scala-effect-systems.typ) | Exposé als Text (statt PDF lesen). Forschungsfragen, Methodik, Zeitplan, Risiken |
| [`README.md`](README.md) | Überblick für Menschen |
| [`todo.md`](todo.md) | Offene Aufgaben |
| [`log/woche1.md`](log/woche1.md) | Was an welchem Tag gemacht wurde |
| [`notes/cats-effect-intro.md`](notes/cats-effect-intro.md) | Ausführliche Notizen: IO vs. Future, Fibers, Resource, Thread-Pools |
| [`notes/cats-effect-tutorial.md`](notes/cats-effect-tutorial.md) | Kurznotizen zum CE-Tutorial |
| [`notes/effect-systems-overview.md`](notes/effect-systems-overview.md) | Erste Gegenüberstellung der drei Ansätze, FP-Videos |
| [`notes/scala.md`](notes/scala.md) | Scala-Grundlagen |
| `test/` | Prototypen, siehe unten |

`#relevant` in den Notizen markiert Beobachtungen, die direkt in den Vergleich eingehen sollen.

## Prototypen in `test/`

| Ordner | Was | Scala / Version |
| --- | --- | --- |
| `hello-world/` | Scala-CLI-Spielwiese (Klassen, Skripte) | Scala 3 |
| `sbt-hello/` | Minimales sbt-Projekt | |
| `quick-start/` | Cats Effect Getting Started | 2.13, CE 3.5.3 |
| `cats-effect-tutorial-series-3.x/` | Offizielles CE-Tutorial (CopyFile, Producer/Consumer) | 2.13, CE 3.5.2 |

Für die Arbeit selbst gilt Scala 3, weil Kyo nur Scala 3 unterstützt.

## Feste Eckdaten aus dem Exposé

- **Fünf Ausbaustufen:** 1 Sequenz · 2 Fehlerbehandlung · 3 Parallel · 4 Timeout/Abbruch · 5 Ressourcen
- **Beispielanwendung:** HTTP-Dienst + PostgreSQL (Docker Compose, gepinntes Image, `orders`-Schema, Reset per Migrationsskript).
  Stufe 5 zweimal gemessen: einfacher identischer DB-Zugriff + jeweils übliche Bibliothek (doobie/skunk vs. Kyo-SQL).
- **Metriken:** LOC (`scalafmt` + `cloc`) · Fehlerklassen-Taxonomie (compile-time / runtime mit Typ-Hinweis / runtime ohne) ·
  Diff-/Boilerplate-Kennzahl zwischen Stufen (Fokus 2→3) · Cognitive-Dimensions-Rubrik (Green & Petre 1996, Clarke 2005)
- **Bias-Gegenmaßnahmen:** Kriterien vor Implementierung fixieren · externer Scala-Review vor finaler Messung · Validitätsabschnitt nach Wohlin 2012
- **Nicht verwendet:** McCabe-Komplexität (ungeeignet für funktionalen Code)
- **Optional:** Resource-Safety-Test mit Toxiproxy (harter DB-Abbruch), nur CE vs. Kyo
- **Abgrenzung:** VirtusLab-Serie „Comparing effect systems in Scala" (Web-Crawler, 6 Ansätze, nur Prosa).
  Eigene `cloc`-Analyse dort: Kyo-Variante nicht die kürzeste.
- **Zeitplan (10 Wochen):** W1–2 Grundlagen + Wertesystem + Setup + Review-Person · W3–6 Implementierung · W7 Review · W8 Messung · W9–10 Schreiben

## Versionen (Stand 2026-12-17, per GitHub-Releases geprüft)

- Kyo: `1.0.0-RC7` (2026-09-28), nur Scala 3. Fest pinnen, Updates nur nach Rückfrage.
- Cats Effect: `3.7.1` (2026-08-23)
