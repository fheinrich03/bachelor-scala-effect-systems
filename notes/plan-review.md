# Review von Repo, Plan und Vorgehen

Stand: 2026-12-17 (Woche 1). Erstellt von Claude, auf Basis von Exposé, `todo.md`, Notizen und Log.
Die Vorschläge sind in [`todo.md`](../todo.md) eingearbeitet.

Seit dem Review geklärt: Bearbeitungsbeginn 14.12.2026, Abgabe 22.02.2027.

## 1. Repo und Plan

Der Plan ist inhaltlich sinnvoll, nur die Reihenfolge sollte sich ändern: Kyo zuerst, Wertesystem parallel zur Einarbeitung,
Mail an den Prof sofort.

**Gut:**

- Exposé: klare Forschungsfrage, messbare Metriken, Bias-Maßnahmen, Risiken mit Backup-Plan
- Repo-Struktur passt, das Tagesprotokoll hilft später beim Methodik-Kapitel
- `#relevant`-Markierungen beibehalten

**Ändern, nach Wichtigkeit:**

1. **Kalender:** Wochen 2 und 3 fallen auf Weihnachten und Neujahr. Mail an Prof. Gärtner und Anfrage an die Review-Person müssen noch in Woche 1 raus.
2. **Kyo zuerst:** Kyo ist der riskanteste Teil (Release Candidate, wenig Material) und noch unberührt. Auch Scala 3 mit einer der
   Bibliotheken lief noch nicht. Der Rest des CE-Tutorials (Producer/Consumer) und Thread-Pools fließen in keine Metrik ein.
3. **Kernlücke:** `Either`, `EitherT` und das Stapeln von Effekten sind das zentrale Konzept der Arbeit und fehlen bisher.
   Grundlage dafür ist, `<-` als `flatMap` zu verstehen.
4. **Fairness der CE-Variante:** `IO` scheitert mit `Throwable`. Idiomatisches Cats Effect braucht in Stufe 2 und 3 deshalb oft kein `EitherT`.
   Die CE-Varianten im VirtusLab-Repo nutzen tatsächlich keins. Ob getypte Fehler Pflicht sind, entscheidet das Ergebnis von Sub-Frage 3.
   Das gehört ins Wertesystem und ist die wichtigste Frage an den Prof.
5. **Stack-Entscheidung fehlt:** HTTP-, JSON- und DB-Bibliothek je Variante sind nicht festgelegt, beeinflussen die Zeilenzahl aber stark.
6. **Lern-Vortrag ist Cats Effect 2:** `ContextShift`, `Timer` und `Blocker` gibt es in CE3 nicht mehr (in den Notizen markiert).

**Erst einarbeiten, dann Wertesystem?** Nicht strikt nacheinander. Zählregeln, Diff-Kennzahl und Auswahl der Cognitive Dimensions brauchen
kein Bibliothekswissen, also jetzt als v0 aufschreiben. Der Mini-Vergleich ist dann ein erklärter Pilotversuch, der v0 schärft.
So ist belegbar, dass die Kriterien vor dem eigentlichen Code feststanden.

## 2. Lerninhalte

Vortrag ansehen, selbst ausprobieren, Demos anpassen: passt. Lernen und Zitieren aber trennen.

- **Zitierbar:** offizielle Doku, Quellcode, Paper, Bücher, Vorträge der Autoren. Gesammelt in [`thesis/candidates.bib`](../thesis/candidates.bib)
- **Nur zum Lernen:** Baeldung, Medium. w3schools hilft bei dem Thema nicht.

| Thema | Quelle | Wofür |
| --- | --- | --- |
| Scala 3, `for`/`flatMap`, `Either` | [Scala 3 Book](https://docs.scala-lang.org/scala3/book/introduction.html), Kapitel [FP](https://docs.scala-lang.org/scala3/book/fp-intro.html) | Grundlage |
| Futures | [Futures and Promises](https://docs.scala-lang.org/overviews/core/futures.html) | Nullpunkt |
| Monad Transformer | [`EitherT`-Doku](https://typelevel.org/cats/datatypes/eithert.html), [Scala with Cats](https://www.scalawithcats.com/) (Kapitel Monad Transformers) | Kern der Arbeit |
| Cats Effect | [Concepts](https://typelevel.org/cats-effect/docs/concepts), [Resource](https://typelevel.org/cats-effect/docs/std/resource) | Stufen 3 bis 5 |
| Kyo | [README](https://github.com/getkyo/kyo/blob/v1.0.0-RC7/README.md), [`kyo-prelude`](https://github.com/getkyo/kyo/blob/v1.0.0-RC7/kyo-prelude/README.md) (`Abort`), [`kyo-core`](https://github.com/getkyo/kyo/blob/v1.0.0-RC7/kyo-core/README.md) (`Sync`, `Async`, `Scope`) | Immer am Tag `v1.0.0-RC7` lesen, nicht auf `main` |
| Kyo-Vortrag | [Flavio Brasil, Lambda Days 2025](https://www.youtube.com/watch?v=y3KiuFczOFE) | Autor erklärt das Design |
| Kyo-Demo | [`kyo-examples/ledger`](https://github.com/getkyo/kyo/tree/v1.0.0-RC7/kyo-examples) | Kleiner HTTP-Dienst |
| Alle drei nebeneinander | [VirtusLab-Repo](https://github.com/lbialy/comparing-effect-systems) | Dasselbe Problem in Futures, CE und Kyo, zugleich Related Work |

- Das VirtusLab-Repo nutzt Kyo `1.0-RC1` und CE `3.6.3`. Die Kyo-API kann von RC7 abweichen.
- **Korrektur:** „Scala with Cats“ ist laut Autor durch [Functional Programming Strategies](https://functionalprogrammingstrategies.com/)
  abgelöst (bisher Preview). Das alte Buch bleibt frei verfügbar, die Beispiele sind Scala 2.13.
- **Korrektur:** Die Ledger-Demo hat eine eigene Datei-/Index-Schicht, keine SQL-Datenbank. Für SQL siehe
  [`kyo-sql`](https://github.com/getkyo/kyo/blob/v1.0.0-RC7/kyo-sql/README.md).

**Programmieraufgabe:** der Mini-Vergleich selbst. Eine winzige Funktion (zwei Aufrufe, einer kann scheitern), dreimal gebaut, Stufe für Stufe erweitert.

## 3. Wie man eine Bachelorarbeit angeht (allgemein)

1. **Frage und Methode zuerst** schriftlich festlegen, bevor gebaut wird.
2. **Das riskanteste Stück zuerst.** Ein dünner Durchstich (eine Stufe, alle Varianten, einmal gemessen) schlägt eine perfekte erste Hälfte.
3. **Von Tag 1 schreiben.** Jede gelesene Quelle sofort mit Literaturangabe und ein bis zwei Sätzen notieren.
4. **Scope verteidigen.** Optionale Teile haben ein festes Entscheidungsdatum und fallen sonst weg.
5. **Puffer einplanen.** Die letzte Woche gehört Korrektur, Formalia und Abgabe.
6. **Ergebnisse früh zeigen.** Eine rohe Tabelle in Woche 4 ist mehr wert als eine schöne in Woche 9.

**Tagesrhythmus** (Faustregeln, keine HTW-Vorgaben):

- 5 bis 6 konzentrierte Stunden an 5 Tagen pro Woche
- Vormittags das Schwere (Code, Schreiben), nachmittags Lesen und Vorträge
- Jeden Tag 30 bis 60 Minuten Text für die Arbeit, auch roh
- Tag beenden mit Log-Eintrag und dem ersten Schritt für morgen

**Austausch mit dem Prof** (Faustregel, seinen Wunsch erfragen):

- Alle zwei Wochen ein kurzes Update per Mail: Stand, nächste Schritte, ein bis zwei konkrete Fragen
- Gespräch an drei Punkten: Wertesystem vor der Implementierung, erste Messergebnisse, Gliederung vor dem Schreiben der Auswertung
- Entscheidungsfragen mit eigenem Vorschlag: „Ich plane X, weil Y. Passt das?“

## 4. Bisheriges Vorgehen daran gemessen

| Punkt | Stand |
| --- | --- |
| Frage und Methode | Erfüllt, das Exposé ist stark |
| Riskantestes zuerst | Offen: begonnen mit dem sichersten Teil (Scala-Basics, CE) statt mit Kyo |
| Von Tag 1 schreiben | Offen: bisher Vortragsmitschriften. Rohtext startet jetzt in `thesis/` |
| Scope | Gut: der Toxiproxy-Test hat ein Entscheidungsdatum |
| Puffer | Knapp: Wochen 9 und 10 enthalten laut Exposé noch vier Kapitel. Deshalb Implementierung und Auswertung früher mitschreiben |
| Prof-Austausch | Offen: erste Mail in Woche 1 |
| Tempo | In Ordnung, aber Woche 1 ist schon 10 % der Zeit |
