source: https://www.youtube.com/watch?v=QW8mAJr0Wso&t=677s

## What is kyo

- not just a effect system library
- a powerfull toolkit for developing with scala
- standalone modules
	- kyo-data (alternatives to EitherT, OptionT, ...)
	- kyo-prelude: Side-effect free algebraic effects
	- kyo-core: effects for IO, Async & Concurrency
	- kyo-scheduler: high performance adaptive scheduler
	- kyo-cats (for easy migration from effect systems)

## What are algebraic effects

### What is an Effect (in FP)
- Descriptions of what you want
- produce what you want **when run**
- Programs as values
- Effects are backed by **suspension**
	- suspension defers a computation until later
	- -> enables retry, delay
- "seperation of execution from definition"
	- flexibility in execution (retry, delay, interrupt)
	- delayed implementation (Clock.live vs Clock.withTimeControl)
> Effects are: descriptions of what you want
> definition and execution are seperated

### What are algebraic effects?
- extensible & composable effects
	- provide fine-grained control over effect handling
	- trivial combination of various abilities
	- separation of effect declaration and implementation

### Why use algebraic effects?

### Why use kyo?
- includes flexible algebraic effects in scala
	- you can define your own effects #relevant
- designed for simplicity and performance
- simple pragramtic apis -> allow users to easily find what they need
- kyo enables custom user effects #relevant 

### Kyo Syntax

> [!note] Vortrag nutzt ältere Kyo-Version. In `1.0.0-RC7`: `IO` → `Sync`, `Resource` → `Scope`, `Result.Fail` → `Result.Failure` (geprüft in den RC7-Quellen).

`val _: String < IO = IO("hello scala.io!")` (RC7: `Sync.defer("hello scala.io!")`)

- `<` Infix 'Pending' Type: Result < Effects
	- String < Sync
- Effects are represented as unordered set
	- File < (Sync & Scope)
	- `Sync & Abort[E]` = `Abort[E] & Sync` (Intersection-Type), anders als `EitherT[IO, E, A]` in CE #relevant

#### Der Pending-Typ A < S

Es ist keine Wildcard. Lies `String < Sync` als „ein String, der noch aussteht (pending), bis der Effekt Sync behandelt wurde“.

Ein `A < S` ist kein fertiger Wert, sondern ein Rezept:
- `A` ist das, was am Ende herauskommt.
- `S` ist die Liste der Effekte, die vorher noch erledigt werden müssen. Man kann sie als offene Anforderungen lesen.
- Handler entfernen Effekte aus `S` (z. B. `Abort.run`). Bei `< Any` ist nichts mehr offen.
- Ein normaler Wert ist schon eine Berechnung: `42` ist ein `Int < Any`.

Beispiel:
```scala
val a: Int < Any                      = 42                           // keine offenen Effekte, praktisch fertig
val b: Int < Sync                     = Sync.defer(readLine().toInt)
val c: Int < (Sync & Abort[ParseErr]) = ...                          // braucht Sync UND Abort-Behandlung
```

So steht es im Quellcode (`kyo/kernel/Pending.scala`):

> „It captures a computation that will eventually produce a value of type A while potentially performing effects of type S along the way.“

#### Kyo Effect Syntax Examples

```scala
object DB:
  def query[A](sql: SQL[A]): Chunk[A] < IO = ???

object Query:
  val _: Chunk[Person] < Any =
    import AllowUnsafe.embrace.danger
    IO.Unsafe.run(DB.query(sql"select * from person limit 5"))
```

> IO (RC7: `Sync`)
> - is just a simple suspension (suspends execution so declaration is just a definition)
> - lets you explicitly tag/label all side effects

- Suspendiert wird durch `Sync.defer { ... }`, nicht durch das Label. Ohne `defer` läuft der Code sofort, auch wenn der Typ `< Sync` sagt #relevant
- Ausgeführt wird erst am Rand des Programms: `KyoApp` oder `Sync.Unsafe.run`
- Wie in Cats Effect (`IO.delay` ↔ `Sync.defer`). Unterschied: Kyo rechnet reinen Code (`map` auf fertigem Wert) sofort aus und führt Effekt für Effekt per Handler aus

### Abort: Short Circuit
![[Pasted image 20261221115722.png]]

Was ist Abort?
- `Abort[E]` ist der Effekt für erwartete Fehler mit Typ `E`
- wie `throw`, aber der Fehler steht in der Signatur und ist ein normaler Wert
- `Abort.fail(e)` bricht ab, `Abort.run` behandelt den Fehler und entfernt `Abort` aus dem Typ
- Abort ist ein Effekt unter vielen, kombinierbar mit anderen: `User < (Sync & Abort[UserError])`
- Future: Fehler unsichtbar (`Throwable`), CE: getypte Fehler nur über `EitherT[IO, E, A]` #relevant

Folie:
- abort shortcircuit: nach `Abort.fail` wird der Rest der Kette übersprungen
- kyo allows to explicitly declare `User < (Sync & Abort[UserError])`
- kein Einpacken nötig: `Abort.fail(...)` und `User(email)` passen ohne `Right`/`IO.pure` zusammen #relevant
- `Abort.run` macht aus dem Fehler einen Wert: `Result[UserError, User]` (`Success`, `Failure`, `Panic`)
- you can trivially switch between effects (2nd example)

### Abort behandeln: `run` und `recover`
Quellen: [kyo-prelude-README](https://github.com/getkyo/kyo/blob/v1.0.0-RC7/kyo-prelude/README.md), [Abort.scala](https://github.com/getkyo/kyo/blob/v1.0.0-RC7/kyo-prelude/shared/src/main/scala/kyo/Abort.scala), [Sync.scala](https://github.com/getkyo/kyo/blob/v1.0.0-RC7/kyo-core/shared/src/main/scala/kyo/Sync.scala) (Tag v1.0.0-RC7). Beispiel: `test/taxonomy-pilot/kyo/ex1_typed_error_forgotten.scala`

**`run`: Effekt ausführen**
- In Kyo ist ein Programm zunächst nur eine Beschreibung: `Order < Abort[NotFound]` sagt, was passieren _kann_, ohne dass schon etwas passiert ist.
- README: „the program stays a value until you run it. To execute, you hand each effect off to a matching handler (`Abort.run`, `Env.run`, `Var.run`, ...)“
- `run` heißt: diesen einen Effekt jetzt ausführen und auflösen. Bei `Abort` wird festgestellt, ob abgebrochen wurde. Ergebnis ist ein Wert vom Typ `Result`: `Success`, `Failure` oder `Panic`.
- Danach steht `Abort` nicht mehr im Typ, weil der Effekt ausgeführt wurde.

**`recover`: Ersatzwert im Fehlerfall**
```scala
Abort.recover[NotFound](_ => "unbekannt")(findOrder(id).map(_.name))
//            ^^^^^^^^  ^^^^^^^^^^^^^^^^  ^^^^^^^^^^^^^^^^^^^^^^^^^
//            1         2                 3
```
In Worten: „Führe `findOrder(id).map(_.name)` aus. Bricht es mit `NotFound` ab, nimm stattdessen `"unbekannt"` und rechne damit weiter.“
1. `[NotFound]`: Typparameter, welcher Fehler behandelt wird. Andere `Abort`-Fehler bleiben im Typ.
2. `(_ => "unbekannt")`: erste Parameterliste, der Handler `NotFound => String`. `_` = Fehlerwert wird nicht gebraucht, ausgeschrieben `(e: NotFound) => "unbekannt"`. Mit Fehlerwert: `e => s"unbekannt: ${e.id}"`
3. `(findOrder(id).map(_.name))`: zweite Parameterliste, die abgesicherte Berechnung.

- Scala erlaubt mehrere Parameterlisten hintereinander, das heißt Currying. Signatur (vereinfacht):
  `def recover[E](onFail: E => B < S)(v: => A < (Abort[E] & S)): (A | B) < (S & Abort[Nothing])`
- `v: => …` ist ein By-Name-Parameter: die Berechnung wird erst in `recover` ausgewertet.
- Erst Handler, dann Berechnung: `E` ist schon bekannt, wenn Scala die Berechnung prüft, und die Berechnung kann als eingerückter Block folgen.
- Typ vorher `String < Abort[NotFound]`, nachher `String < Abort[Nothing]`. `Abort[Nothing]` bleibt, weil `recover` mit einem Handler Panics (unerwartete Exceptions) nicht behandelt.
- Passt trotzdem zu `String < Sync`, weil `opaque type Sync <: Abort[Nothing]` (Sync.scala). Panics auch abfangen: `recover(onFail, onPanic)`.
- README: „use recover when you want recovery only for declared domain errors and want unexpected panics to escape“

### Kyo: Effect Widening
```scala
val a: String < IO = "Hello"
val b: String < (IO & Abort[Exception]) = a
val c: String < (IO & Abort[Exception] & Resource) = b
```

- Ein Wert mit weniger Effekten zählt automatisch auch als Wert mit mehr Effekten, die Effekt-Menge wird „breiter“
- Möglich durch zwei Eigenschaften des Pending-Typs:
	- normaler Wert ist schon eine Berechnung: `"Hello"` ist ein `String < Any` (intern `A | Pending[A, S] | …`)
	- `S` ist kontravariant (`-S`): `String < Any` passt überall, wo `String < S` verlangt ist

### Kyo: Unnested encoding
```scala
object Write:
  def apply[S](v: String < S): Unit < (S & IO) =
    v.map(Buffer.write(_, "output.txt"))

object MyApp:
  val value: Unit < IO                        = Write("Hello, World!")
  val effect: Unit < (IO & Abort[IOException]) = Write(Console.readLine)
  val mapped: Unit < (IO & Abort[IOException]) = value.map(_ => effect)
```

- `Write` nimmt einen String mit beliebigen Effekten `S` und reicht sie durch, dazu kommt `IO` fürs Schreiben
	- `Write("Hello, World!")`: `S = Any` → `Unit < IO`
	- `Write(Console.readLine)`: `S = Sync & Abort[IOException]` (RC7: `readLine: String < (Sync & Abort[IOException])`)
	- `value.map(_ => effect)`: Effekt-Mengen addieren sich von selbst
- Widening pure values as effects enables fluent composition
	- Functions can be defined to accept effects, and values can be passed in: eine Funktion für fertige Werte und Berechnungen
- `F.pure` / `ZIO.succeed` no more: kein Einpacken nötig, in CE dagegen `write(IO.pure("Hello"))` #relevant

Warum `.map` reicht und `.flatMap` nicht nötig ist:
- CE: `map` mit einer Funktion, die `IO` liefert, ergibt `IO[IO[Unit]]` → `flatMap` zum Entschachteln nötig
- Kyo: `def map[B, S2](f: A => B < S2): B < (S & S2)`. `f` darf Effekte haben, das Ergebnis bleibt flach (daher „unnested“), Effekte werden zur Menge zusammengefügt
- Liefert `f` einen normalen Wert, ist das nur der Fall `S2 = Any` (Widening)
- Doku (`Pending.scala`): „Plain values are automatically lifted into the effect context, which means `map` can serve as both `map` and `flatMap`.“
- `flatMap` gibt es nur für `for … yield`, es ist identisch mit `map`

### Unterschiede Cats Effect vs. Kyo #relevant

Gleich:
- Effekte sind Beschreibungen (Werte), ausgeführt wird erst am Rand: `IOApp` / `unsafeRunSync` ↔ `KyoApp` / `Sync.Unsafe.run`
- Seiteneffekte verzögern: `IO.delay(...)` ↔ `Sync.defer(...)`
- Gleiche Falle: `IO.pure(println("x"))` bzw. `println` ohne `Sync.defer` läuft sofort, der Typ erzwingt das Einpacken nicht

Unterschiedlich:
- **Kombinieren von Effekten:** CE stapelt Monad-Transformer (`EitherT[IO, E, A]`), die Reihenfolge der Schichten zählt. Kyo hat eine ungeordnete Menge (`A < (Sync & Abort[E])`)
- **Getypte Fehler:** CE-`IO` kennt nur `Throwable`, getypt nur über `EitherT`. Kyo: `Abort[E]` als normaler Effekt
- **Einpacken:** CE braucht `Right(...)`, `IO.pure(...)`, `EitherT.rightT(...)`, `liftF`. In Kyo ist ein normaler Wert schon eine Berechnung (`User(email)` ist `User < Any`)
- **map vs. flatMap:** CE braucht `flatMap`, sonst entsteht `IO[IO[A]]`. In Kyo reicht `map`, das Ergebnis bleibt flach
- **Reiner Code:** CE verzögert jedes `map`/`flatMap` als `IO`-Knoten. Kyo rechnet `map` auf einem fertigen Wert sofort aus (nur aus dem Quellcode abgeleitet, nicht getestet)
- **Ausführen:** CE startet das ganze `IO` auf einmal. Kyo behandelt Effekt für Effekt per Handler (`Abort.run`, …), echte Seiteneffekte erst beim Behandeln von `Sync`/`Async`
