//> using scala 3.10.1

// Entwicklerfehler F10: Timeout greift nicht, Arbeit läuft weiter (notes/typical-error-kinds.md)
// Frage: Kann der Fehler mit Future (Scala 3.10.1) auftreten?
// Quelle: Stack Overflow 16009837, https://stackoverflow.com/questions/16009837
//         (fehlende Cancellation wird bei Future laut CLAUDE.md nicht bewertet, nur dokumentiert)
//
// Erwartet: kompiliert. Await.result wirft nach 300 ms TimeoutException, saveOrder läuft aber weiter
//           (Future kennt keine Cancellation) und speichert trotzdem. Aufrufer glaubt "nicht angelegt", DB hat sie.
// Actual:   kompiliert ohne Warnung. Runtime: "Timeout, Bestellung gilt als nicht angelegt", danach
//           "gespeichert: Buch" und "Bestellungen in der DB: 1". Wie erwartet.
//           Klasse: Runtime mit Typ-Hinweis (TimeoutException), Folgezustand still falsch (inkonsistent).
//           Wird für Future laut CLAUDE.md nicht bewertet (fehlende Cancellation), nur dokumentiert.
//           (scala-cli, Scala 3.10.1, ohne Flags, 2026-12-24)
// Strenge Flags (-Wall -Werror): keine Warnung, kompiliert.

package errorkinds.future.f10

import java.util.concurrent.TimeoutException
import scala.collection.concurrent.TrieMap
import scala.concurrent.{Await, Future}
import scala.concurrent.ExecutionContext.Implicits.global
import scala.concurrent.duration.*

case class Order(id: Long, name: String)

val db = TrieMap.empty[Long, Order]

def saveOrder(order: Order): Future[Unit] = Future {
  Thread.sleep(1000) // langsame DB
  db.update(order.id, order)
  println(s"gespeichert: ${order.name}")
}

@main def futureF10(): Unit =
  val order = Order(1, "Buch")
  try
    Await.result(saveOrder(order), 300.millis) // Fehler: Timeout bricht saveOrder nicht ab
    println("Bestellung angelegt")
  catch case _: TimeoutException => println("Timeout, Bestellung gilt als nicht angelegt")
  Thread.sleep(1500)
  println(s"Bestellungen in der DB: ${db.size}")
  Await.result(Future.unit, Duration.Inf)
