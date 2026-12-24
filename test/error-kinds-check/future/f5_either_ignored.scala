//> using scala 3.10.1

// Entwicklerfehler F5: Fehlerwert ignoriert, Either im Future verworfen (notes/typical-error-kinds.md)
// Frage: Kann der Fehler mit Future (Scala 3.10.1) auftreten?
// Quelle: kein direkter Beleg, aus dem Pilot abgeleitet (test/taxonomy-pilot/future/ex3_result_ignored.scala);
//         indirekt https://underscore.io/blog/posts/2016/11/24/value-discard.html
//
// Erwartet: kompiliert. Left(NotFound(42)) wird verworfen, der Kunde wird trotzdem belastet. Klasse: still falsch.
// Actual:   kompiliert ohne Warnung. Runtime: "Kunde für Bestellung 42 belastet", obwohl Bestellung 42 nicht existiert.
//           Wie erwartet: still falsch.
//           (scala-cli, Scala 3.10.1, ohne Flags, 2026-12-24)
// Strenge Flags (-Wall -Werror): keine Warnung, kompiliert (`_ <-` im for zählt nicht als verworfener Wert).

package errorkinds.future.f5

import scala.concurrent.{Await, Future}
import scala.concurrent.ExecutionContext.Implicits.global
import scala.concurrent.duration.Duration

case class Order(id: Long, name: String)
case class NotFound(id: Long)

def findOrder(id: Long): Future[Either[NotFound, Order]] =
  Future(if id == 1 then Right(Order(1, "Buch")) else Left(NotFound(id)))

def chargeCustomer(orderId: Long): Future[Unit] =
  Future(println(s"Kunde für Bestellung $orderId belastet"))

@main def futureF5(): Unit =
  val program =
    for
      _ <- findOrder(42) // Fehler: Either-Ergebnis wird ignoriert
      _ <- chargeCustomer(42)
    yield ()
  Await.result(program, Duration.Inf)
