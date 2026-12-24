//> using scala 3.10.1
//> using dep io.getkyo::kyo-core:1.0.0-RC7

// Entwicklerfehler F6: Falscher oder zu breiter Handler (notes/typical-error-kinds.md)
// Frage: Kann der Fehler in Kyo 1.0.0-RC7 noch auftreten?
// Quelle: https://github.com/getkyo/kyo/blob/v1.0.0-RC7/kyo-prelude/README.md (Z. 65: `recover` mit einem Handler lässt Panics
//         durch, mit zweitem Handler werden sie verbraucht; `run` liefert sie im `Result`),
//         https://github.com/getkyo/kyo/blob/v1.0.0-RC7/kyo-core/README.md (Z. 909–911: Interrupt endet als `Result.Panic(Interrupted)`)
//
// Gemeinsamer Bug: `saveOrder` wirft bei zu langem Namen eine Exception (Panic, kein getypter Fehler). Bestellung 1 existiert.
//   A `Abort.run[NotFound]` plus Catch-all `case _` auf `Result`: meldet die Panic als „nicht gefunden“.
//   B `Abort.recover[NotFound](onFail, onPanic)` mit gleichem zweiten Handler: dito.
//   C Fiber wird unterbrochen, `getResult` liefert `Result.Panic(Interrupted)`, Catch-all meldet „nicht gefunden“
//     (prüft die Schlussfolgerung des Sub-Agenten zu Z. 909–911).
//   D `Abort.recover[NotFound](onFail)` mit einem Handler: Panic läuft durch, Programmabbruch (Gegenstück, kein stiller Fehler).
//
// Erwartet: kompiliert. A, B, C geben "Bestellung 1 nicht gefunden" aus, still falsch. D bricht mit IllegalStateException ab,
//           Runtime ohne Hinweis (Typ `String < Sync`).
// Actual:   kompiliert ohne Warnung. Runtime: "A: Bestellung 1 nicht gefunden", "B: Bestellung 1 nicht gefunden",
//           "C: Bestellung 1 nicht gefunden", dann `Panic(java.lang.IllegalStateException: DB: value too long for column name)`
//           mit Stacktrace, "D:" fehlt, exit 1. Wie erwartet, auch C (Interrupt wird geschluckt) bestätigt.
//           (scala-cli, Scala 3.10.1, ohne Flags, 2026-12-24)
// Strenge Flags (-Wall -Werror): kompiliert, abgesehen vom Hinweis `@nowarn annotation does not suppress any warnings`;
//           ausgeblendet keine Warnung. README-Flags: keine Warnung.
//           Nachprüfung Claude (2026-12-24): Der Hinweis `@nowarn annotation does not suppress any warnings` kommt von scala-cli
//           und bricht nicht ab ("Compiled project"); kein -Wconf zum Ausblenden nötig.

package errorkinds.kyo.f6

import kyo.*

case class Order(id: Long, name: String)
case class NotFound(id: Long)

def findOrder(id: Long): Order < (Sync & Abort[NotFound]) =
  if id == 1 then Order(1, "Buch") else Abort.fail(NotFound(id))

// Bug in saveOrder: wirft eine Exception (Panic), kein getypter Fehler
def saveOrder(order: Order): Unit < Sync =
  Sync.defer {
    if order.name.length > 3 then throw new IllegalStateException("DB: value too long for column name")
    println(s"saveOrder: Bestellung ${order.id} gespeichert")
  }

def renameOrder(id: Long, name: String): Unit < (Sync & Abort[NotFound]) =
  findOrder(id).map(order => saveOrder(order.copy(name = name)))

// Variante A: Abort.run plus Catch-all auf Result
def renameA(id: Long, name: String): String < Sync =
  Abort.run[NotFound](renameOrder(id, name)).map {
    case Result.Success(_) => "umbenannt"
    case _                 => s"Bestellung $id nicht gefunden" // FEHLER: fängt auch Panic
  }

// Variante B: recover mit zweitem Handler, der Panics wie NotFound behandelt
def renameB(id: Long, name: String): String < Sync =
  Abort.recover[NotFound](
    _ => s"Bestellung $id nicht gefunden",
    _ => s"Bestellung $id nicht gefunden" // FEHLER: Panic wird als NotFound gemeldet
  )(renameOrder(id, name).andThen("umbenannt"))

// Variante C: Interrupt endet als Result.Panic, Catch-all schluckt ihn
def renameC(id: Long, name: String): String < (Async & Scope) =
  for
    fiber  <- Fiber.init(Async.sleep(1.second).andThen(renameOrder(id, name)))
    _      <- fiber.interrupt
    result <- fiber.getResult
  yield result match
    case Result.Success(_) => "umbenannt"
    case _                 => s"Bestellung $id nicht gefunden" // FEHLER: Interrupt als NotFound gemeldet

// Variante D: recover mit einem Handler, Panic läuft durch
def renameD(id: Long, name: String): String < Sync =
  Abort.recover[NotFound](_ => s"Bestellung $id nicht gefunden")(renameOrder(id, name).andThen("umbenannt"))

object F6 extends KyoApp:
  run {
    for
      a <- renameA(1, "Heft2")
      _ <- Console.printLine(s"A: $a")
      b <- renameB(1, "Heft2")
      _ <- Console.printLine(s"B: $b")
      c <- renameC(1, "Heft")
      _ <- Console.printLine(s"C: $c")
      d <- renameD(1, "Heft2")
      _ <- Console.printLine(s"D: $d")
    yield ()
  }
