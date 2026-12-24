//> using scala 3.10.1
//> using dep io.getkyo::kyo-core:1.0.0-RC7

// Entwicklerfehler F4: Fehler als Exception statt im Typ (`throw` statt `Abort.fail`) (notes/typical-error-kinds.md)
// Frage: Kann der Fehler in Kyo 1.0.0-RC7 noch auftreten?
// Quelle: https://github.com/getkyo/kyo/blob/v1.0.0-RC7/kyo-prelude/README.md (Z. 32: `recover` „leaves it unhandled in `Abort[Nothing]`“),
//         https://github.com/getkyo/kyo/blob/v1.0.0-RC7/kyo-core/shared/src/main/scala/kyo/Sync.scala (Z. 22: Panics in `Abort[Nothing]`)
//
// Fehler: `findOrder` verspricht `Abort[NotFound]`, wirft aber in `Sync.defer` eine Exception. Der Aufrufer behandelt
//         mit `Abort.recover[NotFound]` und hat die feste Signatur `String < Sync`.
// Gegenprobe: Ist der Fehlertyp selbst ein Throwable (`OrderMissing extends Exception`) und wird genau er geworfen,
//         dann fängt `Abort.recover[OrderMissing]` ihn doch (Abort.runWith, Abort.scala RC7: wenn `E <: Throwable` und die
//         Exception passt, wird aus der Panic ein `Failure`).
//
// Erwartet: kompiliert, `String < Sync` wird akzeptiert, weil Sync schon `Abort[Nothing]` enthält: kein Typ-Hinweis.
//           Runtime: Panic mit NoSuchElementException, Programmabbruch. Klasse: Runtime ohne Hinweis. Gegenprobe: "unbekannt (42)".
// Actual:   kompiliert ohne Warnung. Runtime: "Gegenprobe: unbekannt (42)", dann `Panic(java.util.NoSuchElementException: Order 42)`
//           und Stacktrace, "Name:" wird nicht ausgegeben, exit 1. Wie erwartet.
//           (scala-cli, Scala 3.10.1, ohne Flags, 2026-12-24)
// Strenge Flags (-Wall -Werror): kompiliert, abgesehen vom Hinweis `@nowarn annotation does not suppress any warnings`;
//           ausgeblendet keine Warnung. README-Flags: keine Warnung.
//           Nachprüfung Claude (2026-12-24): Der Hinweis `@nowarn annotation does not suppress any warnings` kommt von scala-cli
//           und bricht nicht ab ("Compiled project"); kein -Wconf zum Ausblenden nötig.

package errorkinds.kyo.f4

import kyo.*

case class Order(id: Long, name: String)
case class NotFound(id: Long) // Domänenfehler, kein Throwable

def findOrder(id: Long): Order < (Sync & Abort[NotFound]) =
  Sync.defer {
    if id == 1 then Order(1, "Buch")
    else throw new NoSuchElementException(s"Order $id") // FEHLER: throw statt Abort.fail(NotFound(id))
  }

def orderName(id: Long): String < Sync =
  Abort.recover[NotFound](e => s"unbekannt (${e.id})")(findOrder(id).map(_.name))

// Gegenprobe: Fehlertyp ist ein Throwable und wird geworfen
case class OrderMissing(id: Long) extends Exception(s"Order $id")

def findOrderThrowable(id: Long): Order < (Sync & Abort[OrderMissing]) =
  Sync.defer {
    if id == 1 then Order(1, "Buch")
    else throw OrderMissing(id) // throw statt Abort.fail, aber genau der getypte Fehler
  }

def orderNameThrowable(id: Long): String < Sync =
  Abort.recover[OrderMissing](e => s"unbekannt (${e.id})")(findOrderThrowable(id).map(_.name))

object F4 extends KyoApp:
  run {
    orderNameThrowable(42)
      .map(name => Console.printLine(s"Gegenprobe: $name"))
      .andThen(orderName(42).map(name => Console.printLine(s"Name: $name")))
  }
