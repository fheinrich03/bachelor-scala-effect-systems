= Methodik

// Entwurf (2026-12-24, von Claude nach Felix' Vorgabe formuliert; Felix überarbeitet).
// Grundlage: method/evaluation-framework.md Abschnitt 4, Pilot in test/taxonomy-pilot/.
// Taxonomie-Entscheidungen E1–E6 am 2026-12-24 getroffen. Offen: Einbauregel-Tabelle und Stufen der Umgebungsfehler (nach der Fachlogik).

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

Ein Testfall verbindet zwei Arten von Fehlern:

- Ein _Umgebungsfehler_ hat seine Ursache außerhalb des Programms, etwa beim Client, in der Datenbank
  oder im Netzwerk. Er tritt auch bei korrektem Code auf, zum Beispiel eine unbekannte Bestell-ID oder
  eine abgebrochene Datenbankverbindung.
- Ein _Entwicklerfehler_ ist ein Fehler im Code selbst, zum Beispiel ein Fehler, der nicht behandelt
  wird, oder ein Ergebnis, das verworfen wird.

Geprüft wird, wann ein Entwicklerfehler auffällt, wenn der zugehörige Umgebungsfehler eintritt.
// Begriffe festgelegt 2026-12-24 (Felix). Liste der Entwicklerfehler und Belege: notes/typical-error-kinds.md.
// Kein Glossar-Eintrag (Felix 2026-12-24): eigene Definitionen dieser Arbeit. Abgrenzung zu mistake/fault/failure: ieee_610_12_1990 in candidates.bib.

=== Testfälle <test-cases>

Das Vorgehen lehnt sich an #cite(<gao_bird_barr_2017>, form: "prose") an. Sie nehmen JavaScript-Code
mit einem bekannten Bug, ergänzen von Hand Typannotationen und prüfen, ob Flow oder TypeScript den Bug
melden. Das Ergebnis ist der Anteil der Bugs, den ein Typsystem erkannt hätte; bei ihnen 15 %. Das
untypisierte JavaScript ist dort der Ausgangspunkt. In dieser Arbeit übernehmen Futures diese Rolle:
Sie sind der Nullpunkt, an dem Cats Effect und Kyo gemessen werden. Der Wert des Vergleichs ist, wie
viele typische Entwicklerfehler Cats Effect und Kyo früher oder sichtbarer machen als Futures, und wie
viel Code das kostet.

Anders als bei Gao et al. stammen die Fehler nicht aus echten Projekten, sondern werden gezielt in
korrekten Code eingebaut. Vorbild dafür ist Mutation Testing: Fehler werden „deliberately seeded into
the original program, by simple syntactic changes“, jede Änderung ergibt ein eigenes fehlerhaftes
Programm, einen Mutanten @jia_harman_2011. Die eingebauten Fehler sollen dabei „the mistakes that
programmers often make“ darstellen @jia_harman_2011. Hier entspricht jeder Entwicklerfehler einem
Mutanten. Gemessen wird aber nicht, ob eine Test-Suite ihn findet, sondern in welcher Fehlerklasse er
auffällt.

Dass die Entwicklerfehler typisch sind, ist durch eine Recherche in der Dokumentation der
Bibliotheken, in Issue-Trackern und auf Stack Overflow belegt. Jeder Entwicklerfehler muss außerdem in
den verwendeten Versionen auftreten können; das wurde mit je einem kleinen Programm pro Bibliothek
geprüft.
// Liste und Belege: notes/typical-error-kinds.md (F1, F2, F3, F4, F6, F7, F10, F11, F5 unter Vorbehalt).
// Prüfung: test/error-kinds-check/. Vor dem Zitieren die Belege ohne ✓ prüfen. Ggf. Tabelle der Entwicklerfehler hier einfügen.

Damit die Varianten vergleichbar bleiben, wird jeder Entwicklerfehler nach derselben Regel eingebaut:
an derselben Stelle der Fachlogik, mit der kleinsten Änderung, die den Fehler erzeugt, und ohne die
Signatur der betroffenen Methode zu ändern. Die kleinste Änderung folgt der Annahme des Mutation
Testing, dass Programmierer „tend to develop programs close to the correct version“ (Competent
Programmer Hypothesis) @jia_harman_2011. Für jeden Entwicklerfehler und jede Bibliothek ist die
genaue Form vor der Messung festgelegt.
// Tabelle der Formen je Entwicklerfehler und Bibliothek folgt nach der Fachlogik (03.01.).

=== Umgebungsfehler <environment-failures>

Das Exposé nennt fünf erwartete Fehler aus der Domäne eines HTTP-Dienstes mit Datenbank. Sie werden
übernommen und an drei Stellen präzisiert:

- *Verbindungsabbruch:* Die Datenbank ist nicht erreichbar.
- *Ungültiger Request-Body:* Der Client schickt ungültiges JSON. Das Exposé nennt das
  „Serialisierungsfehler“. Der Name wird geändert, weil PostgreSQL mit _serialization failure_ einen
  Konflikt zwischen Transaktionen bezeichnet @postgres_transaction_iso.
- *Nicht gefundene Ressource:* Eine Bestellung mit der angefragten ID existiert nicht. Streng genommen
  ist das ein erwartetes Ergebnis der Fachlogik und kein Ausfall der Umgebung.
- *Nebenläufigkeitskonflikt:* Zwei Anfragen ändern gleichzeitig dieselbe Bestellung. Damit dabei
  überhaupt ein Fehler entsteht, trägt jede Bestellung eine Versionsnummer. In der Standardeinstellung
  von PostgreSQL (Read Committed) wartet das zweite Update sonst einfach und überschreibt das erste
  ohne Fehler @postgres_transaction_iso.
- *Timeout:* Eine Datenbankabfrage dauert zu lange.

Neu hinzu kommen zwei Umgebungsfehler:

- *Constraint-Verletzung:* Die Datenbank lehnt einen Datensatz ab, etwa eine doppelte Bestellnummer.
  Geprüft wird, ob der Fehler der Datenbank in einen Fehler der Fachlogik übersetzt wird.
- *Erschöpfter Connection-Pool:* Alle Verbindungen zur Datenbank sind belegt. Das macht sichtbar, wenn
  Verbindungen nicht freigegeben werden.

Für keinen dieser Fehler wurde eine Studie gefunden, die ihn als besonders häufig ausweist. Die Liste
erhebt deshalb nicht den Anspruch, die häufigsten Fehler zu enthalten, sondern je einen typischen
Vertreter der Fehler eines solchen Dienstes. Gestützt wird das Vorgehen durch die Beobachtung, dass
Ausfälle oft nicht vom externen Fehler selbst kommen, sondern von seiner Behandlung im Code: In 92 %
der katastrophalen Ausfälle, die #cite(<yuan_2014>, form: "prose") untersucht haben, war die Ursache
„incorrect handling of non-fatal errors explicitly signaled in software“. Genau diese Verbindung aus
Umgebungsfehler und Entwicklerfehler prüft die Taxonomie.
// Abweichung vom Exposé: method/expose-deviations.md Abschnitt 3. Recherche: orga/review-2026-12-24-taxonomy.md Abschnitt 3.
// Yuan et al. untersuchen verteilte Systeme (HDFS, Cassandra u. a.), nicht CRUD-Dienste; in der Validität erwähnen.
// Auslöser und Stufen je Umgebungsfehler: method/evaluation-framework.md E4 (Stufen offen).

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

Für die Zuordnung gelten feste Regeln:

- Das allgemeine `Throwable`, das jeder `Future` und jedes `IO` tragen kann, zählt nicht als
  Typ-Hinweis. Es steht überall und sagt deshalb nichts über den konkreten Fehler.
- Eine Warnung des Compilers zählt nur dann als Compile-Time, wenn das Kompilieren mit den festgelegten
  Einstellungen abbricht (@compiler-flags).
- Ein Fehler gilt als behandelt, wenn er zu einer festgelegten Antwort führt, etwa einer Meldung oder
  einem HTTP-Status. Ihn nur zu verwerfen, ist keine Behandlung.
// Entscheidungen E2.1–E2.3, 2026-12-24 (method/evaluation-framework.md).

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
der Prüfung der Entwicklerfehler getestet: jede Einstellung einzeln und alle zusammen. Nur das Verwerfen eines
Effekts als Anweisung (Szenario 4) fällt durch `-Wnonunit-statement` beim Kompilieren auf, in allen drei
Bibliotheken. `-Wvalue-discard` ändert nur einen Fall bei Futures, `-language:strictEquality` keinen.
// Quelle: test/flag-matrix.sh, test/flag-matrix-result.tsv (2026-12-24). Prüfung der Entwicklerfehler: test/error-kinds-check/.
// Entscheidung Felix 2026-12-24: strictEquality für alle Varianten. Sensitivitätsanalyse: test/flag-matrix.sh.
// Entscheidung E3, 2026-12-24 (method/evaluation-framework.md). Alternative -Wall -Werror verworfen, weil sie über beide Dokus hinausgeht.

=== Kodierung der Fehler <error-encoding>

Jede Variante kodiert Fehler so, wie es die Dokumentation der Bibliothek zeigt:

- *Futures:* Ein Fehler lässt den Future mit einer Exception fehlschlagen. Das ist der Weg, den die
  Scala-Dokumentation beschreibt: Wirft die Berechnung eine Exception, „we say that the Future was
  failed with that exception“ @scala_futures. Der Typ `Future[Order]` zeigt den Fehler nicht.
- *Cats Effect:* zweimal gemessen, einmal mit Exceptions im `IO` und einmal mit dem Fehlertyp in
  `EitherT[IO, NotFound, Order]`. Typelevel selbst rät inzwischen davon ab, `EitherT` mit
  Bibliotheken für Nebenläufigkeit wie fs2 zu kombinieren, weil „the practical outcomes can be very
  unintuitive“ @spiewak_2025_mtl. Die Variante mit `EitherT` wird trotzdem in allen Stufen gemessen,
  denn genau diesen Monad-Transformer-Aufwand untersucht die Arbeit. Ab Stufe 3 (parallele Ausführung)
  ist ihr Ergebnis vor diesem Hintergrund zu lesen. Als Alternative empfiehlt Typelevel Cats MTL, das
  eigene Fehlertypen „without requiring complex monad transformers“ erlaubt @spiewak_2025_mtl. Diese
  Variante wird nicht gemessen.
  // Entscheidung Felix 2026-12-24: EitherT behalten, MTL nur erwähnen. Ggf. auch in Kap. 2 (Monad Transformer) und Kap. 7.
- *Kyo:* Der Fehlertyp steht als `Abort[NotFound]` im Effekttyp.

Auch bei Futures lässt sich der Fehlertyp mit `EitherT` nachrüsten. Die Cats-Dokumentation zeigt
`EitherT` sogar an einem Beispiel mit `Future[Either[String, Double]]` @cats_eithert. Die Auswertung
unterscheidet deshalb, ob eine Bibliothek einen Entwicklerfehler von sich aus sichtbar macht oder ob
man den Fehlertyp selbst ergänzen muss, und wie viel Code das kostet.
// Entscheidung Felix 2026-12-24: Futures mit Exception (Variante B). Future + EitherT nicht gemessen: gleiche EitherT-API wie bei CE, Aufwand dort ablesbar. Auswertungsfragen: method/evaluation-framework.md, Abschnitt 4 „Auswertung: erzwungen oder nachrüstbar“.
// Der Pilot nutzte für Futures noch Future[Either] (siehe unten), das ist dort als Gegenstück zu IO[Either] beabsichtigt.

=== Ablauf der Messung <measurement-procedure>

Jede Kombination aus Entwicklerfehler und Umgebungsfehler lässt sich ohne Änderung am Code
nachvollziehen:

- Jeder Entwicklerfehler liegt als eigene kleine Datei vor. Sie enthält nur die geänderte Methode, die
  die korrekte Methode der Anwendung ersetzt.
- Fehler, die zur Runtime auffallen, prüft eine Test-Suite: Sie startet die Anwendung mit dem
  Entwicklerfehler, löst den passenden Umgebungsfehler aus und hält fest, wie das Programm reagiert.
- Ob ein Entwicklerfehler schon beim Kompilieren auffällt, prüft ein Skript. Es kompiliert jede Datei
  mit und ohne die festgelegten Einstellungen.

Ein Werkzeug, das Kompilierfehler innerhalb der Test-Suite prüft (`compileErrors` in munit), wurde
verworfen: Es meldet nur Typfehler, nicht die Fehler, die erst durch die Einstellungen in
@compiler-flags entstehen. Grenzfälle der Zuordnung werden mit Begründung protokolliert.
// Entscheidung E5, 2026-12-24. Test zu compileErrors: test/munit-compile-errors-check/.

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

  Das widerspricht der README von Kyo in derselben Version. Dort heißt es: „an error path left
  unhandled does not compile“ @kyo_readme_rc7. Ein eigener Test ist anders ausgefallen: Ein Programm,
  das einen `Abort[NotFound]` bis zu `KyoApp` durchreicht, kompiliert und stürzt erst zur Runtime ab.
  Die README des Moduls kyo-core nennt den Grund: Der `run`-Block nimmt `A < (Async & Scope & Abort[Any])`
  an @kyo_core_readme. Die Aussage stimmt nur, wenn ein Wert ohne `KyoApp` ausgeführt wird: `.eval`
  verweigert der Compiler, solange `Abort` im Typ steht. Am Programmrand ist Cats Effect damit strenger,
  denn `IOApp` verlangt ein `IO[Unit]` (Szenario 3b).
  // Test: test/program-boundary-check/ (kyo-app kompiliert, kyo-eval und ce-ioapp nicht), 2026-12-24.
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
