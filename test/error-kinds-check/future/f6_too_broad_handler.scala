//> using scala 3.10.1

// Entwicklerfehler F6: Falscher oder zu breiter Handler (notes/typical-error-kinds.md)
// Frage: Kann der Fehler mit Future (Scala 3.10.1) auftreten?
// Quelle: https://gist.github.com/djspiewak/ac72649347dc2ce3c384f996d3ea7a58 (CE/EitherT; für Future kein eigener Beleg)
//
// Erwartet: kompiliert. recover { case _ => ... } fängt auch die SQLException (DB nicht erreichbar)
//           und meldet "nicht gefunden". Echte Störung wird verdeckt. Klasse: still falsch.
// Actual:   kompiliert ohne Warnung. Runtime: "Bestellung 1 nicht gefunden", die SQLException ist verschwunden.
//           Wie erwartet: still falsch.
//           (scala-cli, Scala 3.10.1, ohne Flags, 2026-12-24)
// Strenge Flags (-Wall -Werror): keine Warnung, kompiliert.

package errorkinds.future.f6

import java.sql.SQLException
import scala.concurrent.{Await, Future}
import scala.concurrent.ExecutionContext.Implicits.global
import scala.concurrent.duration.Duration

case class Order(id: Long, name: String)
case class NotFound(id: Long) extends Exception(s"order $id not found")

def findOrder(id: Long): Future[Order] =
  Future(throw SQLException(s"connection refused while loading order $id")) // echte Störung: DB nicht erreichbar

@main def futureF6(): Unit =
  val program = findOrder(1)
    .map(order => s"gefunden: ${order.name}")
    .recover { case _ => "Bestellung 1 nicht gefunden" } // Fehler: gemeint war nur NotFound
    .map(println)
  Await.result(program, Duration.Inf)
