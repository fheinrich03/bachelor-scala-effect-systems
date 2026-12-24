//> using scala 3.10.1

// Entwicklerfehler F1: Effekt verworfen, als Anweisung statt verkettet (notes/typical-error-kinds.md)
// Frage: Kann der Fehler mit Future (Scala 3.10.1) auftreten?
// Quelle: https://contributors.scala-lang.org/t/pre-sip-limiting-value-discards/3729
//
// Erwartet: kompiliert. Future startet sofort, saveOrder läuft also, wird aber nicht abgewartet.
//           countOrders liest die DB, bevor gespeichert ist: falsche Anzahl, kein Absturz. Klasse: still falsch.
// Actual:   kompiliert ohne Warnung. Runtime: "Bestellungen in der DB: 0" (gespeichert wird erst danach, 200 ms Verzögerung).
//           Wie erwartet: still falsch. Ein Fehler in saveOrder ginge zusätzlich unbeobachtet verloren.
//           (scala-cli, Scala 3.10.1, ohne Flags, 2026-12-24)
// Strenge Flags (-Wall -Werror): Kompilierfehler, Warnung E176 `unused value of type scala.concurrent.Future[Unit]`
//           (Zeile 35, -Wnonunit-statement). Mit den Flags also Compile-Time.

package errorkinds.future.f1

import scala.collection.concurrent.TrieMap
import scala.concurrent.{Await, Future}
import scala.concurrent.ExecutionContext.Implicits.global
import scala.concurrent.duration.Duration

case class Order(id: Long, name: String)

val db = TrieMap.empty[Long, Order]

def saveOrder(order: Order): Future[Unit] = Future {
  Thread.sleep(200)
  db.update(order.id, order)
}

def countOrders(): Future[Int] = Future(db.size)

@main def futureF1(): Unit =
  val program =
    saveOrder(Order(1, "Buch")) // Fehler: als Anweisung, nicht mit flatMap verkettet
    countOrders().map(n => println(s"Bestellungen in der DB: $n"))
  Await.result(program, Duration.Inf)
