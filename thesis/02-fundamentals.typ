= Grundlagen

// Grundlagen: Typsysteme und Scala als Basis (Rohtext)
// Entwurf von Claude (2026-12-22), im KI-Protokoll erfasst (orga/ai-usage.md). Felix überarbeitet und formuliert selbst.
// Scala-Aussagen am 2026-12-22 gegen die verlinkten Seiten der offiziellen Doku geprüft.
// Cardelli: Seitenzahlen beziehen sich auf das PDF, Buchseiten vor dem Zitieren im Buch nachschlagen.

== Typsysteme

// Begriffe nach Cardelli, auf Englisch ohne Übersetzung (Regel in CLAUDE.md). Kursiv nur bei der Definition, alle Begriffe im Glossar.

Diese Arbeit vergleicht Effect-Systems unter anderem nach ihrer Typsicherheit. Um Inkonsistenz bei den Begrifflichkeiten zu vermeiden, werden Begriffsdefinitionen einheitlich von
#cite(<cardelli2004>, form: "prose") übernommen. Es werden die Wörter _Type_ und _Typing_ nur für Konzepte zur Compile-Time verwendet,
Prüfungen zur Runtime heißen _dynamic checking_ statt _dynamische Typisierung_
@cardelli2004[S. 1].

=== Execution Errors

Der grundlegende Zweck eines Type Systems ist nach Cardelli, das Auftreten von _Execution Errors_
während der Runtime eines Programms zu verhindern @cardelli2004[S. 1].
Gilt das für alle Programme, die sich in einer Sprache ausdrücken lassen, heißt die Sprache
_type sound_.
// Achtung: Cardellis Glossar (S. 37f.) trennt type soundness (keine Forbidden Errors) von type safety
// (keine Untrapped Errors). "Typsicher" als Übersetzung von type sound war falsch. Siehe Glossar.

Was als Execution Error zählt, ist dabei nicht selbstverständlich. Neben offensichtlichen
Abstürzen gibt es Fehler, die Daten unbemerkt beschädigen. Zugleich gibt es Fehler wie die Division
durch null oder das Dereferenzieren von `nil`, die Type Systems normalerweise _nicht_ verhindern
@cardelli2004[S. 2]. Auch in einer Statically Checked Language bleibt also eine Klasse von Fehlern,
über die der Typ eines Ausdrucks nichts aussagt.

=== Typed und Untyped Languages

Ein _Type_ ist bei Cardelli eine obere Grenze für die Werte, die eine Variable während der Ausführung
annehmen kann. Hat `x` den Typ `Boolean`, ist `not(x)` in jedem Programmlauf sinnvoll
@cardelli2004[S. 2]. Sprachen, in denen Variablen solche Typen erhalten können, heißen _Typed Languages_.
Untyped Languages schränken die Werte nicht ein; Operationen können dort auf unpassende Argumente
treffen und liefern dann einen beliebigen Wert, einen Fehler, eine Exception oder ein unbestimmtes
Verhalten.

Das _Type System_ ist der Teil einer Typed Language, der die Typen aller Ausdrücke verfolgt und
darüber entscheidet, ob ein Programm sich korrekt verhält. Eine Sprache ist typed, weil es ein
Type System für sie gibt, unabhängig davon, ob Typen im Quelltext stehen: _Explicitly Typed Languages_
schreiben die Typen aus, _Implicitly Typed Languages_ leiten sie ab @cardelli2004[S. 2].

// Bezug zur Methodik: Deshalb gilt im Wertesystem die Regel "explizite Rückgabetypen an öffentlichen Methoden"
// (method/evaluation-framework.md, 1.4). Ein Fehler im abgeleiteten Typ ist sonst nicht im Quelltext sichtbar.

=== Trapped Errors und Safe Languages

Cardelli unterscheidet zwei Arten von Execution Errors @cardelli2004[S. 3]:

- _Trapped Errors_ beenden die Berechnung sofort, etwa eine Division durch null.
- _Untrapped Errors_ bleiben eine Zeit lang unbemerkt und führen später zu
  beliebigem Verhalten, etwa ein Lesezugriff über das Ende eines Arrays hinaus ohne Grenzprüfung.

Ein Programmteil ist _safe_, wenn er keine Untrapped Errors verursachen kann; eine
Sprache, in der alle Programmteile safe sind, ist eine _Safe Language_. Untyped Languages
erreichen Safety durch Prüfungen zur Runtime, Typed Languages durch das Zurückweisen
von Programmen zur Compile-Time, die potenziell nicht safe sind; viele kombinieren beides @cardelli2004[S. 3].

=== Forbidden Errors und well behaved Programme

Typed Languages wollen meist mehr als Safety. Dazu legt eine Sprache eine Teilmenge der
Execution Errors als _Forbidden Errors_ fest. Sie umfasst alle Untrapped Errors
und einen Teil der Trapped Errors. Ein Programm, in dem kein Forbidden Error auftritt, ist
_well behaved_. Für eine Sprache, in der alle zulässigen Programme well behaved sind
(_Strongly Checked Language_), gilt @cardelli2004[S. 3]:

+ Es treten keine Untrapped Errors auf (Safety).
+ Es tritt keiner der als forbidden festgelegten Trapped Errors auf.
+ Andere Trapped Errors können auftreten. Sie zu vermeiden, liegt in der Verantwortung der
  Programmierenden.

_Statically Checked Languages_ setzen dieses Verhalten durch eine Prüfung zur Compile-Time durch, das
_Typechecking_. Ein Programm, das sie besteht, ist _well typed_, sonst _ill typed_. Ill typed heißt
nicht zwingend fehlerhaft: Es kann auch bedeuten, dass der Typechecker das gute Verhalten lediglich
nicht garantieren konnte @cardelli2004[S. 3f.].

=== Folgerung für diese Arbeit

// Eigene Übertragung auf Effect-Systems, nicht bei Cardelli. Vor dem Schreiben als eigene Einordnung kennzeichnen.

Auf der Java Virtual Machine enden Runtime-Fehler als Exceptions; im Sinne Cardellis sind sie
Trapped Errors. Die drei untersuchten Ansätze unterscheiden sich daher nicht in der Safety, sondern
darin, welche Trapped Errors ihr Typ ankündigt und welche er zu Forbidden Errors macht,
also zur Compile-Time erzwingt, dass sie behandelt werden. Daraus ergeben sich die drei
Fehlerklassen dieser Arbeit:

#table(
  columns: 2,
  [*Fehlerklasse*], [*Einordnung nach Cardelli*],
  [Compile-Time], [Der nicht behandelte Fehlerfall macht das Programm ill typed; es wird nicht übersetzt.],
  [Runtime mit Typ-Hinweis], [Trapped Error, kein Forbidden Error, den der Typ des Ausdrucks ankündigt.],
  [Runtime ohne Hinweis], [Trapped Error, kein Forbidden Error, über den der Typ nichts aussagt (Punkt 3 oben).],
)

// Genaue Abgrenzung der Klassen: method/evaluation-framework.md (Fehlerklassen-Taxonomie, noch offen).

== Scala als Grundlage

Futures, Cats Effect und Kyo sind Bibliotheken; was sie über Fehler im Typ ausdrücken können, hängt
davon ab, was das Typsystem von Scala anbietet. Dieser Abschnitt fasst die dafür relevanten
Sprachmittel von Scala 3 zusammen.

=== Statische Typisierung und Type Inference

Scala ist statisch typisiert, fühlt sich nach der offiziellen Dokumentation aber oft flexibel und
dynamisch an, weil Typen in vielen Fällen nicht ausgeschrieben werden müssen: Der Compiler leitet sie
per _Type Inference_ ab @scala3_book_types_intro. Nach Cardelli ist Scala damit eine Typed Language, die
explicit und implicit Typing mischt.

```scala
val n = 1            // abgeleitet: Int
val s: String = "a"  // explizit
```

=== Die Typhierarchie

Alle Typen in Scala bilden eine Hierarchie @scala3_book_first_look_types:

- `Any` ist der Obertyp aller Typen (_top type_).
- `AnyVal` umfasst die Werttypen wie `Int` und `Boolean`; sie können nicht `null` sein.
- `AnyRef` umfasst die Referenztypen und entspricht auf der JVM `java.lang.Object`.
- `Nothing` ist Untertyp aller Typen (_bottom type_). Typischer Einsatz ist, eine Nicht-Terminierung
  anzuzeigen, etwa eine geworfene Exception.
- `Null` ist Untertyp aller Referenztypen. Die Dokumentation bezeichnet die Verwendung von `null` als
  schlechte Praxis.

// Dass ein throw-Ausdruck den Typ Nothing hat, sagt die Doku nur indirekt. Vor dem Schreiben in der Spezifikation belegen.
Für die Fehlerbetrachtung sind die beiden letzten Punkte entscheidend. Weil eine geworfene Exception den
Typ `Nothing` hat und `Nothing` zu jedem Typ passt, kann jeder Ausdruck eine Exception werfen, ohne dass sein Typ es
zeigt. Weil `Null` Untertyp aller Referenztypen ist, kann jeder Wert vom Typ `String` zur Runtime
`null` sein. Das ist genau der Fall des Dereferenzierens von `nil`, den Cardelli als typischerweise nicht
verhinderten Fehler nennt @cardelli2004[S. 2].

Scala 3 bietet dafür eine optionale Änderung an: Mit dem Compiler-Flag `-Yexplicit-nulls` ist `Null`
nicht mehr Untertyp jedes Referenztyps @scala3_ref_explicit_nulls. Ein möglicher `null`-Wert muss dann
ausdrücklich im Typ stehen, etwa als `String | Null`.
// Schreibweise `String | Null` in der Referenzseite nachlesen, bisher nur die Aussage zur Hierarchie geprüft. Das Feature ist experimentell und standardmäßig ausgeschaltet.

// Offen für das Wertesystem: Werden -Yexplicit-nulls oder andere Flags für alle Varianten gesetzt? (Entscheidung E3)

=== Exceptions stehen nicht im Typ

Scala übernimmt von Java das Konstrukt `try`/`catch`/`finally` und erlaubt Pattern Matching auf die
verschiedenen Exceptions @scala3_book_control_structures. Anders als Java prüft Scala aber nicht, ob
Exceptions behandelt werden: Die experimentelle Erweiterung _safer exceptions_ beschreibt die heutigen
Exceptions in Scala als _unchecked_ und stellt fest, dass sie im Typsystem nicht sichtbar sind
@scala3_ref_canthrow. Die Erweiterung führt mit `CanThrow` eine Prüfung ein, ist aber nur über
`import language.experimental.saferExceptions` verfügbar. Javas geprüfte Exceptions gelten dort als
im Prinzip richtig, in der Praxis aber weithin als Fehlgriff @scala3_ref_canthrow.

Ohne diese Erweiterung fällt jede Exception in Scala in die Klasse _Runtime ohne Hinweis_: Die
Signatur `def find(id: Long): Order` sagt nicht, dass `find` fehlschlagen kann.

=== Fehler als Werte: `Option`, `Try` und `Either`

Die funktionale Programmierung in Scala verzichtet deshalb auf `null` und Exceptions. Funktionale
Methoden werfen keine Exceptions, sondern geben Werte wie `Option`, `Try` oder `Either` zurück
@scala3_book_fp_errors. Der mögliche Fehler wird so Teil des Rückgabetyps:

```scala
def find(id: Long): Option[Order]                // kein Ergebnis möglich
def parse(s: String): Try[Order]                 // beliebiger Throwable möglich
def load(id: Long): Either[NotFound, Order]      // genau benannter Fehler möglich
```

// Die drei Signaturen sind eigene Beispiele, nicht aus der Doku.

Die drei Typen kündigen den Fehler unterschiedlich genau an: `Option` sagt nur, _dass_ ein Ergebnis
fehlen kann, `Try` legt den Fehler auf `Throwable` fest, `Either` benennt den Fehlertyp. Für die
Taxonomie dieser Arbeit sind das Typ-Hinweise unterschiedlicher Schärfe.

=== Generische Typen und Higher-Kinded Types

Klassen und Traits können Typen als Parameter in eckigen Klammern erhalten, etwa `Stack[A]`
@scala3_book_generics. Geht man eine Stufe weiter, nimmt ein Typparameter selbst einen Typkonstruktor
auf. Solche _Higher-Kinded Types_ sind Typkonstruktoren wie `List` oder `Map`
@scala3_ref_kind_polymorphism. Sie erlauben Code, der über „irgendeinen Effekt `F`“ abstrahiert, und
sind die Grundlage für Typen wie `F[A]` in Cats Effect.

// Belegen, wie Cats Effect F[_] verwendet (Doku Cats Effect, Typeclasses), bevor es hier steht.

=== Type Classes

_Type Classes_ fügen einem bestehenden Datentyp neues Verhalten hinzu, ohne Vererbung zu verwenden. In
Scala 3 sind sie Traits mit einem oder mehreren Typparametern, deren Implementierungen als
`given`-Instanzen bereitgestellt werden @scala3_book_type_classes. Cats und Cats Effect bauen ihre
Abstraktionen auf Type Classes auf.

// Letzten Satz mit der Cats-Effect-Doku belegen (z. B. Typeclasses-Seite), dann zitieren.

=== `for`-Comprehensions

`for`-Comprehensions sind in Scala keine eigene Kontrollstruktur, sondern werden in Aufrufe von vier
Methoden übersetzt: `map`, `withFilter`, `flatMap` und `foreach` @scala_spec_213_expressions. Damit
lässt sich jeder Typ, der diese Methoden anbietet, in sequenzieller Schreibweise verwenden:

```scala
for
  a <- loadUser(id)
  b <- loadOrders(a)
yield b
// entspricht: loadUser(id).flatMap(a => loadOrders(a).map(b => b))
```

// Die Spezifikation ist die von Scala 2.13. Prüfen, ob die Scala-3-Referenz eine eigene Stelle dazu hat.

Ausbaustufe 1 (sequenzielle Komposition) beruht in allen drei Varianten auf diesem Mechanismus. Die
Übersetzung setzt voraus, dass alle Generatoren einer Comprehension denselben äußeren Typ haben. Liefert
ein Schritt `IO[A]` und ein anderer `IO[Either[E, A]]`, passen sie nicht ohne Weiteres zusammen. An
dieser Stelle setzen Monad Transformers wie `EitherT` an (Abschnitt TODO).

// Die Aussage "gleicher äußerer Typ" folgt aus den Übersetzungsregeln (flatMap von IO erwartet eine Funktion nach IO[B]).
// Vor dem Schreiben mit @cats_eithert belegen.

=== Union Types und Intersection Types

Scala 3 kennt zwei Typoperatoren, die für die Kombination von Fehlern und Effekten wichtig sind
@scala3_book_union_types @scala3_book_intersection_types:

- Der _Union Type_ `A | B` beschreibt Werte, die _entweder_ vom Typ `A` _oder_ vom Typ `B` sind.
- Der _Intersection Type_ `A & B` beschreibt Werte, die _zugleich_ vom Typ `A` und vom Typ `B` sind.

Beide Operatoren sind kommutativ: `A | B` ist derselbe Typ wie `B | A`, `A & B` derselbe wie `B & A`.
Damit lassen sich mehrere mögliche Fehler (`NotFound | Timeout`) oder mehrere Anforderungen ohne
festgelegte Reihenfolge ausdrücken.

// Bezug zu Kyo: Effektmengen wie `A < (Sync & Abort[E])` nutzen Intersection Types, die Reihenfolge der Effekte zählt daher nicht
// (notes/kyo-intro.md, gegen RC7 geprüft). Vor dem Zitieren im kyo-README (Tag v1.0.0-RC7) belegen, dann @kyo_readme_rc7.

=== Zwischenfazit

Scala liefert die Bausteine, aber keine fertige Antwort auf die Frage, wie Fehler und Effekte im Typ
erscheinen. Exceptions sind ungeprüft und unsichtbar; `Option`, `Try` und `Either` machen Fehler
sichtbar, lassen sich mit anderen Effekten aber nur über einheitliche äußere Typen in einer
`for`-Comprehension kombinieren. Higher-Kinded Types und Type Classes sind die Grundlage für Cats Effect,
Union und Intersection Types die Grundlage für Kyo. Die folgenden Abschnitte zeigen, wie die
beiden Bibliotheken diese Mittel einsetzen.

== Kyo

// Entwurf von Felix (vorher thesis/01-introduction/kyo.typ).
Kyo is a Scala

// Einleitung Kyo (Entwurf, 2026-12-24, nach Felix' Vorgabe formuliert; Felix ergänzt noch).
// Belege: kyo-prelude-README, Tag v1.0.0-RC7, Einleitung und Abschnitt „Abort“.
In Kyo steht im Typ, welche Effekte ein Programm noch ausführen muss. Ein Wert vom Typ `A < S` liefert
ein Ergebnis vom Typ `A`, sobald die Effekte in `S` ausgeführt sind @kyo_prelude_readme. Eine Funktion,
die eine Bestellung sucht und abbricht, wenn es sie nicht gibt, hat zum Beispiel den Rückgabetyp
`Order < Abort[NotFound]`. Dieser Typ sagt, was passieren _kann_, ohne dass schon etwas passiert ist.
Solange niemand die Effekte ausführt, ist das Programm nur eine Beschreibung. Die Dokumentation
formuliert das so: „the program
stays a value until you run it. To execute, you hand each effect off to a matching handler (`Abort.run`,
`Env.run`, `Var.run`, ...)“ @kyo_prelude_readme.

- `run` heißt also: Diesen einen Effekt jetzt ausführen und auflösen. Bei `Abort` wird dabei festgestellt,
  ob abgebrochen wurde oder nicht. Das Ergebnis ist ein Wert vom Typ `Result`: `Success`, `Failure` oder
  `Panic` @kyo_prelude_readme.
- Danach steht `Abort` nicht mehr im Typ, weil der Effekt ausgeführt wurde.
