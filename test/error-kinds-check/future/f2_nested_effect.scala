//> using scala 3.10.1

// Entwicklerfehler F2: Verschachtelter Effekt, map statt flatMap (notes/typical-error-kinds.md)
// Frage: Kann der Fehler mit Future (Scala 3.10.1) auftreten?
// Quelle: https://underscore.io/blog/posts/2016/11/24/value-discard.html
//
// Erwartet: kompiliert. Wegen des Rückgabetyps Future[Unit] wird der innere Future[Unit] per Value Discard zu Unit,
//           er läuft zwar (eager), wird aber nicht abgewartet. Ausgabe "versendet: false". Klasse: still falsch.
// Actual:   kompiliert ohne Warnung. Runtime: "versendet: false". Wie erwartet: still falsch.
//           (scala-cli, Scala 3.10.1, ohne Flags, 2026-12-24)
// Strenge Flags (-Wall -Werror): Kompilierfehler, Warnung E175 `discarded non-Unit value of type
//           scala.concurrent.Future[Unit]` (Zeile 35, -Wvalue-discard).
//           Gegenprobe ohne Rückgabetyp an shipOrder (Typ wird Future[Future[Unit]]): auch mit -Wall -Werror
//           KEINE Warnung, Runtime weiterhin "versendet: false". Der Compiler-Schutz hängt also an der Typannotation.

package errorkinds.future.f2

import scala.collection.concurrent.TrieMap
import scala.concurrent.{Await, Future}
import scala.concurrent.ExecutionContext.Implicits.global
import scala.concurrent.duration.Duration

case class Order(id: Long, name: String, shipped: Boolean)

val db = TrieMap(1L -> Order(1, "Buch", shipped = false))

def findOrder(id: Long): Future[Order] = Future(db(id))

def saveOrder(order: Order): Future[Unit] = Future {
  Thread.sleep(200)
  db.update(order.id, order)
}

def shipOrder(id: Long): Future[Unit] =
  findOrder(id).map(order => saveOrder(order.copy(shipped = true))) // Fehler: map statt flatMap

@main def futureF2(): Unit =
  val program = shipOrder(1).map(_ => println(s"versendet: ${db(1).shipped}"))
  Await.result(program, Duration.Inf)
