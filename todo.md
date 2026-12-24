# Todo

Stand: 2026-12-24 (Woche 2). **Abgabe: Montag, 22.02.2027.** Begründung der Reihenfolge: [`orga/plan-review.md`](orga/plan-review.md).

Jeden Tag: 30 bis 60 Minuten Rohtext in `thesis/`, neue Quellen in `thesis/candidates.bib`, Log-Eintrag.

## Kalender bis zur Implementierung

Ordnet die Aufgaben unten Tagen zu. Annahme: 24.–27.12. und 31.12.–01.01. frei. Verschiebt sich etwas, hier nachziehen.

| Tag | Aufgaben |
| --- | --- |
| Mo 21.12. | ✅ Mail an Prof. Gärtner · ✅ Wertesystem-Gerüst (Codezeilen, Diff-Kennzahl), lesen und entscheiden · Rohtext Monad-Transformer-Problem |
| Di 22.12. | ✅ Review-Person → Belegpflicht entschieden · ✅ KI-Protokoll anlegen · ✅ Wertesystem: Fehlerklassen-Taxonomie (Gerüst E1–E6) · ✅ Cardelli, Glossar, Rohtext Kap. 2 · Rohtext Monad-Transformer-Problem (von Mo verschoben) · nachmittags Kyo-READMEs (`kyo-prelude`, `kyo-core`) fertig lesen |
| Mi 23.12. | ✅ Gao et al. Methodik · ✅ Taxonomie-Pilot ex1–ex3 (Kyo, CE) · ~~getypte Fehler~~ (24.12. entschieden: beide CE-Varianten) · Cognitive Dimensions → nach 28.12. verschoben · Kyo-Vortrag Lambda Days |
| Do 24.12. | eigentlich frei. ✅ Pilot: ex3b (`EitherT`), ex4, Future-Variante, Flag-Test (E3) · ✅ E2.1 und E6 entschieden · ✅ Rohtext Kap. 4 · ✅ E2 komplett entschieden · offen: E1, E3 |
| Fr 25. – So 27.12. | frei |
| Mo 28.12. | ~~Taxonomie-Entscheidungen~~ (am 24.12. erledigt, Rest nach der Fachlogik) · **Cognitive Dimensions** anfangen (Green & Petre 1996, Clarke 2005 S. 131f.) · `for`/`flatMap`, `Either`, `EitherT` lesen |
| Di 29.12. | Pilot Stufe 1 und 2 in allen drei Varianten |
| Mi 30.12. | Pilot Stufe 3 und 4 |
| Do 31.12. – Fr 01.01. | frei |
| Sa 02.01. | Pilot Stufe 5 · Pilot mit v0-Regeln messen, Regeln nachschärfen · VirtusLab-Serie lesen |
| So 03.01. | **Wertesystem v1 fixieren** (commit + Tag) · Stack festlegen · Fachlogik skizzieren |
| Mo 04.01. | Setup (Docker Compose, Migration, sbt-Multiprojekt), rutscht damit in Woche 4 · Format festlegen, falls Antwort vom Prof da |

## 1. Sofort raus

- [x] **Mail an Prof. Gärtner** (2026-12-21): Stand und Absichten zu Umfang (~50 Seiten), Sprache (Deutsch, Englisch okay?),
  KI-Nutzung, Format (Typst, Vorlage?), Code (öffentliches GitHub-Repo, sonst HTW-GitLab), Updates alle zwei Wochen + Termin Anfang Januar.
  Antwort abwarten und Entscheidungen hier eintragen. Fachfragen (getypte Fehler, Metrik-Definitionen) erst beim Termin im Januar, gesammelt in [`orga/supervisor-questions.md`](orga/supervisor-questions.md).
- [x] ~~Externe Review-Person anfragen~~: vorerst ersetzt durch Belegpflicht (Entscheidung 2026-12-22, `method/evaluation-framework.md` Abschnitt 3).
  Mit Prof klären, steht in [`orga/supervisor-questions.md`](orga/supervisor-questions.md)

## Formalia (laut [Richtlinie WiSe 26/27](https://ai.htw-berlin.de/files/Stg/AI/Richtlinie_Abschlussarbeit_AI.pdf))

- [ ] **Format:** Vorlage, Seitenränder, Schrift, Zeilenabstand festlegen (Abschnitt 2.4.2: mit Gutachter abstimmen). Hängt an der Antwort des Profs.
  Danach Typst-Grundgerüst in `thesis/` (Deckblatt laut Anhang A der Richtlinie, Seitennummerierung römisch/arabisch, Verzeichnisse)
- [ ] **KI-Abschnitt** (Pflichtbestandteil „Eigenständigkeitserklärung und KI-Verzeichnis“, Abschnitt 2.3):
  - [x] KI-Protokoll angelegt (`orga/ai-usage.md`, 2026-12-22), wird ab jetzt laufend geführt
  - [ ] HTW-Vorlage holen: [Eigenständigkeit erklären, KI-Verzeichnis](https://www.htw-berlin.de/lehre/lehre-gestalten/ki-in-lehre-und-pruefungen/eigenstaendigkeit-erklaeren-ki-verzeichnis)
  - [ ] Regeln aus der Antwort des Profs übernehmen, Abschnitt in der Arbeit schreiben (Woche 10)
- [ ] **Titel prüfen (Woche 8, ab 01.02., drei Wochen vor Abgabe):** Passt „Typsicherheit“ noch zu dem, was gemessen wurde?
  Bei Cardelli ist _type safety_ nur „keine untrapped errors“, gemeint ist eher _type soundness_ (`thesis/glossary.typ`, Kap. 2).
  Antwort von Gärtner dazu berücksichtigen (`orga/supervisor-questions.md`), ggf. Titeländerung beantragen.
- [ ] Bib-Eintrag `htw_richtlinie_ai_2024` auf Stand WiSe 26/27 aktualisieren, 10-Wochen-Aussage dort prüfen
- [ ] **Repo vor der Abgabe zugänglich machen:** Die Arbeit verlinkt `thesis_repo` und `test/taxonomy-pilot` (Kap. 4), das Repo ist privat.
  Öffentlich oder HTW-GitLab je nach Antwort des Profs (Mail 2026-12-21). Vorher klären, ob `src/` (Literatur-PDFs) mit veröffentlicht werden darf.
  Links auf einen Commit oder Tag pinnen.

## 2. Kyo und Kernkonzept (bis So 20.12.)

Alle Prototypen in **Scala 3**, Versionen fest pinnen.

- [ ] **Kyo lesen**, am Tag `v1.0.0-RC7`: [README](https://github.com/getkyo/kyo/blob/v1.0.0-RC7/README.md) (`A < S`),
  [`kyo-prelude`](https://github.com/getkyo/kyo/blob/v1.0.0-RC7/kyo-prelude/README.md) (`Abort`),
  [`kyo-core`](https://github.com/getkyo/kyo/blob/v1.0.0-RC7/kyo-core/README.md) (`Sync`, `Async`, `Scope`, `KyoApp`)
- [ ] **Kyo-Vortrag:** [Flavio Brasil, Lambda Days 2025](https://www.youtube.com/watch?v=y3KiuFczOFE)
- [ ] **Kyo-Mini-Programm** (`test/kyo-hello/`), Version `1.0.0-RC7`
- [ ] **`for`/`flatMap`, `Either`, `EitherT`:** [Scala 3 Book, FP](https://docs.scala-lang.org/scala3/book/fp-intro.html),
  [`EitherT`-Doku](https://typelevel.org/cats/datatypes/eithert.html)
- [ ] **Cats-Effect-Mini-Programm** in Scala 3 (`test/cats-effect-hello/`), Version 3.7.1
- [ ] Notizen in `notes/kyo-intro.md`, Auffälligkeiten mit `#relevant` markieren

## 3. Wertesystem v0 (parallel zu 2, fertig bis Mi 23.12.)

Datei: `method/evaluation-framework.md`. Braucht noch kein Bibliothekswissen.

- [ ] **Code-Umfang:** Was zählt (nur Fachlogik? Imports? Tests?), `cloc` nach `scalafmt`, `.scalafmt.conf` festschreiben
- [ ] **Kombinierbarkeit:** Diff-Kennzahl genau definieren (z. B. hinzugefügte + geänderte Zeilen zwischen Stufe n und n+1, per `git diff --numstat`)
- [ ] **Typsicherheit:** Fehlerklassen-Taxonomie (compile-time / runtime mit Typ-Hinweis / runtime ohne Hinweis / still falsch, vorläufig), Liste erwarteter Fehler
  (Verbindungsabbruch, Serialisierung, nicht gefunden, Nebenläufigkeitskonflikt, Timeout)
  - [x] Pilot `test/taxonomy-pilot/` (ex1–ex4, Future, CE, Kyo, Flag-Test), 2026-12-23/24
  - [x] E2.1 (`Throwable` ist kein Typ-Hinweis), E2.2 (Warnung zählt nur mit `-Werror` als Compile-Time), E2.3 (`.value.void` ist kein neuer Fall), E6 (CE mit `Throwable` und `EitherT`), 2026-12-24
  - [x] Liste der Entwicklerfehler festgelegt (2026-12-24): F1, F2, F3, F4, F6, F7, F10, F11, F5 unter Vorbehalt (`notes/typical-error-kinds.md`)
  - [ ] Ergebnis der Aktualitätsprüfung ansehen (`test/error-kinds-check/`, Abschnitt „Aktualität“ in `notes/typical-error-kinds.md`)
  - [ ] Einbauregel je Entwicklerfehler festlegen (gleich in allen Varianten), siehe „Aktualität“ in `notes/typical-error-kinds.md`
  - [x] E3 Flags (2026-12-24): Set aus der Kyo-README für alle Varianten, inkl. `-language:strictEquality`, in Kap. 4 begründet. `CanEqual`-Zeilen getrennt zählen (Abschnitt 1.3, entschieden). Flag-Matrix: nur F1/ex4 (und Future F2) ändern sich
  - [ ] **Review lesen:** `orga/review-2026-12-24-taxonomy.md` (Entscheidungen prüfen, Recherche Umgebungsfehler, offene Fragen A–H)
  - [x] E1 Variante C: Umgebungsfehler × Entwicklerfehler (2026-12-24)
  - [x] E4 Liste der Umgebungsfehler, E5 Protokoll (2026-12-24)
  - [ ] Einbauregel fertig (Formen je Entwicklerfehler und Bibliothek) und E4-Stufen, nach der Fachlogik (03.01.)
- [x] **Getypte Fehler:** nicht auf den Prof warten, CE einmal mit `Throwable` und einmal mit `EitherT` messen (2026-12-24, E6). Zeitgrenze Ende Woche 5
- [ ] **Cognitive Dimensions (so bald wie möglich, ab 28.12.):** Green & Petre 1996 und Clarke 2005 (S. 131f.) lesen, Dimensionen auswählen, Skala und Fragen festlegen.
  Quellen in `src/expose/expose.bib` (`green_petre_1996`, `clarke2005`, PDF-Link dort)

## 4. Mini-Vergleich als Pilotversuch (Woche 2 bis 3, bis So 03.01.)

Eine winzige Funktion (zwei Aufrufe, einer kann scheitern), dreimal gebaut. Kein fertiger Code. Im Wertesystem als Pilot dokumentieren.

- [ ] Stufe 1, Sequenz (`for`-Comprehension)
- [ ] Stufe 2, Fehler (`Throwable` und `EitherT` in CE vs. `Abort[E]` in Kyo)
- [ ] Stufe 3, Parallel (`parTupled` vs. `Async.zip`)
- [ ] Stufe 4, Timeout (`timeout` vs. `Async.timeout`)
- [ ] Stufe 5, Ressource (`Resource` vs. `Scope`)
- [ ] Alle Stufen einmal mit den v0-Regeln messen, Regeln nachschärfen
- [ ] Auswertung (Kap. 6/7) nach „erzwungen / nachrüstbar / nimmt die Bibliothek es ab / nicht erreichbar“ gliedern (Wertesystem Abschnitt 4)
- [ ] **Related Work:** VirtusLab-Serie Teil 1 bis 3 lesen, [Repo](https://github.com/lbialy/comparing-effect-systems) ansehen
  (`future`, `cats`, `kyo`, Achtung Kyo RC1), Notizen in `notes/`

## 5. Vor der Implementierung (bis So 03.01.)

- [ ] **Wertesystem v1 fixieren:** committen und taggen, damit der Zeitpunkt belegbar ist (Pre-Registration-light)
- [ ] **Stack festlegen:** HTTP-, JSON- und DB-Bibliothek je Variante, mit Begründung (beeinflusst die Zeilenzahl)
- [ ] **Fachlogik skizzieren:** Endpunkte, `orders`-Schema, was genau jede Stufe hinzufügt
- [ ] **Setup:** Docker Compose mit gepinntem PostgreSQL-Image, Migrationsskript, sbt-Multiprojekt mit `futures`, `cats-effect`, `kyo`

## 6. Danach

| Woche | Zeitraum | Ziel |
| --- | --- | --- |
| 4 | 04.01. – 10.01. | Stufe 1 und 2 in allen drei Varianten, erste rohe Messtabelle, Wertesystem mit Prof besprechen |
| 5 | 11.01. – 17.01. | Stufe 3 und 4, Entscheidung optionaler Toxiproxy-Test |
| 6 | 18.01. – 24.01. | Stufe 5 (beide DB-Varianten), Rohtext Grundlagen, Related Work, Methodik fertig |
| 7 | 25.01. – 31.01. | Belegtabelle prüfen (oder externer Review, je nach Antwort vom Prof), Korrekturen |
| 8 | 01.02. – 07.02. | Finale Messung, Auswertung schreiben, Ergebnisse mit Prof besprechen · **Titel prüfen:** Typsicherheit vs. type soundness (siehe Formalia) |
| 9 | 08.02. – 14.02. | Diskussion, Fazit, Einleitung. **Vollständiger Entwurf steht am 14.02.** |
| 10 | 15.02. – 21.02. | Nur Korrektur, Formalia (Deckblatt, Eigenständigkeitserklärung), Puffer |
| | **Mo 22.02.** | **Abgabe** (Ziel: schon am 21.02. einreichen) |

## Optional, nur bei Zeit

- [ ] Rest des [Cats-Effect-Tutorials](https://typelevel.org/cats-effect/docs/tutorial) (Producer/Consumer), fließt in keine Metrik ein
