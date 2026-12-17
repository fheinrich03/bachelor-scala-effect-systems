Futures vs. Cats Effect vs. Kyo

-> Typsicherheit, Boilerplate und Kombinierbarkeit von Effekten

### scala.concurrent.Future
- Komposition über `map`/`flatMap` bzw. `for`-Comprehension. Callbacks (`onComplete`) gibt es auch, sie lassen sich aber nicht verketten
- startet sofort bei Erzeugung
- Fehler: immer `Throwable`, nicht im Typ sichtbar

### Cats Effect
- beschreibt einen Ablauf zunächst nur als Wert, mit Ressourcen-Garantien über `Resource`/`bracket`
- Fehler: `IO[A]` scheitert mit `Throwable`, ebenfalls nicht im Typ sichtbar
- `EitherT` wird erst nötig, wenn Fehler **getypt** sein sollen (`EitherT[IO, AppError, A]`)

#relevant Fehlerbehandlung + Nebenläufigkeit geht in Cats Effect auch ohne Monad Transformer, solange `Throwable` reicht.
Die Cats-Effect-Varianten im [VirtusLab-Repo](https://github.com/lbialy/comparing-effect-systems) nutzen kein `EitherT`/`OptionT` (geprüft 2026-12-17).
Ob getypte Fehler Pflicht sind, muss deshalb vor der Implementierung feststehen.

### Kyo

- löst dieselbe Aufgabe über einen einzigen, generischen Mechanismus (algebraische Effekte, Infix-Typ `A < S`) statt über verschachtelte Monad-Transformer
  ([Kyo README](https://github.com/getkyo/kyo/blob/v1.0.0-RC7/README.md))
- Fehler: getypt über `Abort[E]`, sichtbar in `S`

---

## Functional Programming 

1. [Functional Programming in 40 Minutes • Russ Olsen • GOTO 2024](https://www.youtube.com/watch?v=QujM1S3tP-I&t=1754s)
2. [Functional programming - A general introduction](https://www.youtube.com/watch?v=8z_bUIl_uPo)

- theoretische Grundlage ist das Lambda-Kalkül. Funktionen sind wie in der Mathematik: gleiche Eingabe, gleiche Ausgabe
- Besteht aus einer Komposition von Funktionen (Abbildungen einer Menge auf eine andere)

#relevant für mich scheint es als wenn Kyo die ehrlichste Methode ist die dem Prinzip von Funktionaler Programmierung am treuesten bleibt
- Persönlicher Eindruck vor der Messung, kein Ergebnis. Für den Validitäts-Abschnitt (Bewertungs-Bias) merken.
