= Methodik

// Entwurf (2026-12-24, von Claude nach Felix' Vorgabe formuliert; Felix überarbeitet).
// Grundlage: method/evaluation-framework.md Abschnitt 4, Pilot in test/taxonomy-pilot/.
// Die Taxonomie-Entscheidungen E1–E6 sind noch offen; was hier steht, ist vorläufig.

== Ausgangshypothese

// Ggf. in die Einleitung verschieben.
Die Ausgangshypothese lautet: Kyo bietet gegenüber Cats Effect mehr Typsicherheit und weniger Raum
für Fehler des Entwicklers, und das mit weniger Code. Diese Arbeit prüft die Hypothese. Typsicherheit, Code-Umfang und
der Spielraum für Fehler des Entwicklers sind dabei nicht unabhängig voneinander, wie der Pilot in
@pilot zeigt. Die Methode muss sie deshalb gemeinsam betrachten.

== Fehlerklassen-Taxonomie <taxonomy>

=== Ziel

Für eine feste Liste typischer Fehler, in allen Varianten gleich umgesetzt, wird geprüft, _wann_ und
_wie_ der Fehler auffällt. Ein gutes Ergebnis heißt: Möglichst viele Fehler landen in einer frühen oder
sichtbaren Klasse. „Typsicherer“ bedeutet in dieser Arbeit konkret, dass mehr Fehler früher oder
sichtbarer auffallen.

=== Fehlerklassen

Von gut nach schlecht:

+ *Compile-Time:* Der Fehler fällt beim Kompilieren auf, also vor dem Start.
+ *Runtime mit Typ-Hinweis:* Der Fehler tritt erst zur Runtime auf, der Typ hat ihn aber angekündigt.
+ *Runtime ohne Hinweis:* Der Fehler tritt zur Runtime auf, der Typ sagt nichts darüber.
+ *Still falsch:* Es gibt keinen Absturz, aber das Ergebnis ist falsch. Der Fehler wird verworfen,
  und das Programm läuft weiter, als wäre nichts passiert.

Die ersten drei Klassen stammen aus dem Exposé. Die vierte ist durch den Pilot (@pilot) hinzugekommen.
Sie liegt außerhalb der Fehlerarten nach #cite(<cardelli2004>, form: "prose"): Das Programm verhält sich
so, wie es geschrieben ist, es tritt also kein Execution Error auf. Falsch ist es trotzdem.

// Abweichung vom Exposé, siehe method/expose-deviations.md Abschnitt 2 (Status vorläufig).

=== Compiler-Einstellungen <compiler-flags>

Ob ein Fehler beim Kompilieren auffällt, hängt auch von den Einstellungen des Compilers ab (@pilot,
Szenario 4). Damit das Ergebnis nicht von einer eigenen Wahl abhängt, gelten für alle Varianten die
Einstellungen, die die Dokumentation empfiehlt. Kyo nennt drei Optionen als erforderlich, weil sie
„common mistakes (silently discarded effects, untyped equality)“ abfangen @kyo_readme_rc7:

- `-Wvalue-discard`: warnt, wenn ein Ergebnis, das nicht `Unit` ist, verworfen wird.
- `-Wnonunit-statement`: warnt, wenn ein solcher Ausdruck als eigene Anweisung steht.
- `-Wconf:msg=(unused.*value|discarded.*value|pure.*statement):error`: macht aus diesen beiden
  Warnungen Fehler, die das Kompilieren abbrechen.
- `-language:strictEquality`: erlaubt `==` nur zwischen Typen, die ausdrücklich als vergleichbar
  gekennzeichnet sind (`CanEqual`).

Cats Effect empfiehlt dieselbe Warnung für Anweisungen, die nicht `Unit` sind
@cats_effect_getting_started. Die Einstellungen gelten deshalb für Futures, Cats Effect und Kyo gleich.
Andere Warnungen werden nicht zu Fehlern. Zusätzlich wird protokolliert, wie die Fehler ohne diese
Einstellungen auffallen.

`-language:strictEquality` kostet Code, weil verglichene Typen `CanEqual` brauchen. Da die Fachlogik in
allen Varianten gleich ist, betrifft das vor allem dieselben Domänentypen. Diese Zeilen werden beim
Code-Umfang getrennt ausgewiesen.

Wie stark das Ergebnis von den einzelnen Einstellungen abhängt, wurde an allen Programmen des Pilots und
der Prüfung der Fehlerarten getestet: jede Einstellung einzeln und alle zusammen. Nur das Verwerfen eines
Effekts als Anweisung (Szenario 4) fällt durch `-Wnonunit-statement` beim Kompilieren auf, in allen drei
Bibliotheken. `-Wvalue-discard` ändert nur einen Fall bei Futures, `-language:strictEquality` keinen.
// Quelle: test/flag-matrix.sh, test/flag-matrix-result.tsv (2026-12-24). Prüfung der Fehlerarten: test/error-kinds-check/.
// Entscheidung Felix 2026-12-24: strictEquality für alle Varianten. Sensitivitätsanalyse: test/flag-matrix.sh.
// Entscheidung E3, 2026-12-24 (method/evaluation-framework.md). Alternative -Wall -Werror verworfen, weil sie über beide Dokus hinausgeht.

== Pilot zur Fehlerklassen-Taxonomie <pilot>

Vor der Implementierung wurde die Taxonomie an kleinen Prototypen mit Futures, Cats Effect und Kyo erprobt.
Ziel des Pilots war nicht zu messen, sondern zu prüfen, ob die Fehlerklassen und das Vorgehen tragen.
Alle Szenarien verwenden denselben Fehler: Eine Bestellung mit der ID 42 existiert nicht. Futures
kodieren den Fehler wie Cats Effect als `Either` (`Future[Either[NotFound, Order]]`). Der Code liegt im Repository der Arbeit @thesis_repo im Ordner
#link("https://github.com/fheinrich03/bachelor-scala-effect-systems/tree/main/test/taxonomy-pilot")[`test/taxonomy-pilot`].
// Link vor der Abgabe auf einen Commit oder Tag pinnen. Das Repo ist derzeit privat (Stand 2026-12-24).

Die Szenarien:

- *Szenario 1, Fehler im Typ, Behandlung vergessen:* Zwingt der Typ dazu, den Fehler zu behandeln?
  In allen drei Bibliotheken bricht das Kompilieren ab (Compile-Time).
- *Szenario 2, Fehler nur als Exception:* Was passiert mit einem Fehler, den der Typ nicht kennt?
  In allen drei Bibliotheken stürzt das Programm zur Runtime ab (Runtime ohne Hinweis).
- *Szenario 3, Fehler im Typ, Ergebnis ignoriert:* Kann ein Fehler, der im Typ steht, unbemerkt verloren
  gehen? Hier unterscheiden sich die Ergebnisse, siehe unten. Futures verhalten sich wie Cats Effect.
- *Szenario 3b, wie Szenario 3, in Cats Effect mit `EitherT`:* Gegenprobe zu Szenario 3.
- *Szenario 4, Effekt als Anweisung:* Fällt auf, wenn ein Effekt nie Teil des Programms wird? In Cats
  Effect und Kyo wird er nie ausgeführt, bei Futures läuft er unkontrolliert nebenher. Ohne zusätzliche
  Compiler-Flags gibt es keine Warnung, mit `-Wall` warnt der Compiler in allen drei Bibliotheken.

=== Beispiel: Szenario 3

```scala
// Kyo
findOrder(42).andThen(Console.printLine("bestellt"))
// Cats Effect
findOrder(42).flatMap(_ => IO.println("bestellt"))
```

Beide Zeilen sagen: „Hol die Bestellung, ignoriere das Ergebnis, gib ‚bestellt‘ aus.“ Das ist so, als
würde ein Bestellsystem „bestellt“ melden, ohne zu prüfen, ob es den Artikel gibt.

- *Kyo* (`Order < Abort[NotFound]`): `Abort` ist ein Effekt, kein Wert. Der Rückgabetyp enthält
  `Abort[NotFound]`. `andThen` kann `Abort` nicht vom Typ trennen, sondern verwirft nur den Wert, also die
  Bestellung. Die ganze Zeile hat deshalb weiter `Abort` im Typ: `Unit < (Abort[NotFound] & Sync)`.
  Tritt der Fehler ein (`Abort.fail`), wird der zweite Teil von `andThen` nicht ausgeführt, „bestellt“
  erscheint nicht. `Abort` verschwindet erst aus dem Typ, wenn ein Handler wie `Abort.run` oder
  `Abort.recover` den Fehler behandelt.
  Der Compiler meldet trotzdem keinen Fehler, weil `KyoApp` unbehandelte Fehler am Programmrand annimmt.
  Das Programm stürzt mit `NotFound(42)` ab. Klasse: Runtime mit Typ-Hinweis, denn der Typ hat den Fehler
  angekündigt.
  // Beleg: KyoApp.scala, Tag v1.0.0-RC7 (run nimmt Abort[Any] an); vor dem Zitieren als Quelle aufnehmen.
- *Cats Effect* (`IO[Either[NotFound, Order]]`): Der Fehler ist nur ein Wert im `IO`, nämlich
  `Left(NotFound(42))`. Aus Sicht von `IO` ist alles gut gegangen. Die Funktion `_ => …` verwirft das
  `Either` und damit auch den Fehler. Die ganze Zeile hat den Typ `IO[Unit]`, der Fehler steht danach also
  auch nicht mehr im Typ. „bestellt“ wird ausgegeben, es gibt keinen Absturz. Das Programm ist
  still falsch.

Der Unterschied liegt darin, wie der Fehler kodiert ist: Bei Kyo ist er Teil des Ablaufs, bei `Either`
im `IO` nur ein Wert. Einen Wert kann man versehentlich verwerfen.

In der Gegenprobe (Szenario 3b) ist der Fehler mit `EitherT[IO, NotFound, Order]` kodiert. Das Programm
kompiliert, und „bestellt“ erscheint nicht. `EitherT` bricht den Ablauf also ab wie `Abort` in Kyo. Am
Programmrand muss der Fehler allerdings behandelt werden, weil `IOApp` ein `IO[Unit]` verlangt. Fehlt die
Behandlung, bricht das Kompilieren ab wie in Szenario 1. Kyo verlangt das nicht, weil `KyoApp`
unbehandelte Fehler annimmt.

=== Ergebnisse

+ *Die drei Klassen des Exposés reichen nicht.* Szenario 3 in Cats Effect und mit Futures passt in keine von ihnen.
  Deshalb ist die Klasse „still falsch“ hinzugekommen (@taxonomy).
+ *Das Ergebnis hängt von der Kodierung des Fehlers ab, nicht nur von der Bibliothek.* Szenario 3 vergleicht
  eigentlich `Abort` mit `Either` im `IO`. Mit `EitherT` erreicht Cats Effect in diesem Szenario ein
  ähnliches Verhalten wie Kyo. Welches Muster pro Bibliothek gemessen wird, muss daher vor der Messung
  feststehen und begründet sein.
+ *Fehler, die nicht im Typ stehen, unterscheiden die Bibliotheken nicht* (Szenario 2).
+ *Typsicherheit, Code-Umfang und der Spielraum für Fehler des Entwicklers hängen zusammen.* Das Beispiel
  zeigt: Dieselbe Typsicherheit lässt sich in Cats Effect mit einem anderen Muster erreichen, das mehr Code
  erfordert. Die Taxonomie allein entscheidet den Vergleich deshalb nicht. Sie zeigt, ob die Typsicherheit
  gleich ist. Was sie kostet, messen der Code-Umfang und die Diff-Kennzahl.
+ *Compiler-Flags können die Klasse verschieben.* In Szenario 4 macht `-Wall` aus „still falsch“ eine
  Warnung, in Szenario 3 ändert es nichts. Die Flags müssen deshalb vor der Messung feststehen und für
  alle Varianten gleich sein (@compiler-flags). Mit den dort festgelegten Einstellungen bricht das
  Kompilieren in Szenario 4 ab, alle anderen Szenarien bleiben unverändert.

Der Pilot umfasst vier kleine Szenarien und belegt die Ausgangshypothese nicht. Er zeigt an einem
Beispiel, dass die drei Kriterien nicht unabhängig voneinander sind und eine Methode nötig ist, die sie
gemeinsam vergleicht.

== Repository und Ordnerstruktur

Code, Messregeln und Material zur Arbeit liegen im Repository @thesis_repo. Die wichtigsten Ordner:

#table(
  columns: 2,
  [*Ordner*], [*Inhalt*],
  [`thesis/`], [Text der Arbeit (Typst), eine Datei pro Kapitel, Literaturverzeichnis],
  [`method/`], [Wertesystem und Messregeln (`evaluation-framework.md`), Abweichungen vom Exposé (`expose-deviations.md`)],
  [`test/`], [Prototypen, darunter der Pilot zur Fehlerklassen-Taxonomie (`test/taxonomy-pilot/`)],
  [`notes/`], [Lernnotizen zu Scala, Cats Effect und Kyo mit Quellen],
  [`orga/`], [Organisation, darunter das Verzeichnis der KI-Nutzung (`ai-usage.md`)],
  [`log/`], [Wöchentliches Arbeitsprotokoll],
)

// Folgt: Ordner der Beispielanwendung (drei Varianten × fünf Ausbaustufen) und der Messdaten.
// Vor dem Veröffentlichen klären: src/ enthält Literatur-PDFs (Urheberrecht), ggf. nicht mit veröffentlichen.
