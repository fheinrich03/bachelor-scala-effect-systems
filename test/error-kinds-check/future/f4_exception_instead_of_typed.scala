//> using scala 3.10.1

// Entwicklerfehler F4: Fehler als Exception statt im Typ (notes/typical-error-kinds.md)
// Frage: Kann der Fehler mit Future (Scala 3.10.1) auftreten?
// Quelle: https://docs.scala-lang.org/overviews/core/futures.html
//
// Erwartet: kompiliert. findOrder verspricht Either[NotFound, Order], wirft aber NoSuchElementException.
//           Der Aufrufer behandelt Left vollständig, die Exception läuft am Handler vorbei. Klasse: Runtime ohne Hinweis.
// Actual:   kompiliert ohne Warnung. Runtime: `java.util.NoSuchElementException: key not found: 42` aus Await.result,
//           der Left-Zweig ("nicht gefunden") wird nie erreicht. Wie erwartet: Runtime ohne Hinweis.
//           (scala-cli, Scala 3.10.1, ohne Flags, 2026-12-24)
// Strenge Flags (-Wall -Werror): keine Warnung, kompiliert.

package errorkinds.future.f4

import scala.concurrent.{Await, Future}
import scala.concurrent.ExecutionContext.Implicits.global
import scala.concurrent.duration.Duration

case class Order(id: Long, name: String)
case class NotFound(id: Long)

val db = Map(1L -> Order(1, "Buch"))

def findOrder(id: Long): Future[Either[NotFound, Order]] =
  Future(Right(db(id))) // Fehler: db(id) wirft NoSuchElementException statt Left(NotFound(id))

@main def futureF4(): Unit =
  val program = findOrder(42).map {
    case Right(order)       => println(s"gefunden: ${order.name}")
    case Left(NotFound(id)) => println(s"Bestellung $id nicht gefunden")
  }
  Await.result(program, Duration.Inf)
