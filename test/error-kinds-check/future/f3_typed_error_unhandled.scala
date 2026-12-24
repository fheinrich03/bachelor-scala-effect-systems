//> using scala 3.10.1

// Entwicklerfehler F3: Getypter Fehler nicht behandelt (notes/typical-error-kinds.md)
// Frage: Kann der Fehler mit Future (Scala 3.10.1) auftreten?
// Quelle: https://github.com/getkyo/kyo/blob/v1.0.0-RC7/README.md (Z. 11, für Future kein eigener Beleg)
//
// Erwartet: kompiliert. Der Left-Fall fehlt im Pattern Match, Runtime MatchError.
// Actual:   kompiliert, aber schon OHNE Flags Warnung E029 `match may not be exhaustive. It would fail on pattern
//           case: Left(_)` (Zeile 29). Runtime: `scala.MatchError: Left(NotFound(42))`, Programm bricht ab.
//           Klasse ohne Flags: Runtime mit Typ-Hinweis (Exhaustivity-Warnung beim Kompilieren, Fehler zur Runtime).
//           (scala-cli, Scala 3.10.1, ohne Flags, 2026-12-24)
// Strenge Flags (-Wall -Werror): Kompilierfehler (dieselbe Warnung E029). Mit den Flags also Compile-Time.
//           Hinweis: Nur diese Schreibweise (Pattern Match) wird geprüft. Wer Left gar nicht anfasst
//           (z. B. Ergebnis ignorieren), landet bei F5.

package errorkinds.future.f3

import scala.concurrent.{Await, Future}
import scala.concurrent.ExecutionContext.Implicits.global
import scala.concurrent.duration.Duration

case class Order(id: Long, name: String)
case class NotFound(id: Long)

def findOrder(id: Long): Future[Either[NotFound, Order]] =
  Future(if id == 1 then Right(Order(1, "Buch")) else Left(NotFound(id)))

@main def futureF3(): Unit =
  val program = findOrder(42).map { case Right(order) => // Fehler: Left-Fall fehlt
    println(s"gefunden: ${order.name}")
  }
  Await.result(program, Duration.Inf)
