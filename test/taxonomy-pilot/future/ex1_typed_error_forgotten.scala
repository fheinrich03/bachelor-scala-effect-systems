//> using scala 3.10.1

// Szenario 1: Fehler steht im Typ (Either), Behandlung vergessen.
// Frage: Zwingt der Typ dazu, einen Fehler zu behandeln, der im Typ steht?
// Die Signatur von `describe` ist vorher festgelegt: Future[String], also kein Fehler im Typ.
//
// Erwartet: Compile-Fehler. Im Future steckt ein Either, `.name` gibt es auf Either nicht.
//           Klasse: Compile-Time.
// Actual:   Compile-Fehler in Zeile 25: `value name is not a member of Either[NotFound, Order]`. Wie erwartet.
//           (scala-cli, Scala 3.10.1, ohne zusätzliche Compiler-Flags, 2026-12-24)

package pilot.future.ex1

import scala.concurrent.{Await, Future}
import scala.concurrent.ExecutionContext.Implicits.global
import scala.concurrent.duration.Duration

case class Order(id: Long, name: String)
case class NotFound(id: Long)

def findOrder(id: Long): Future[Either[NotFound, Order]] =
  Future(if id == 1 then Right(Order(1, "Buch")) else Left(NotFound(id)))

def describe(id: Long): Future[String] =
  findOrder(id).map(_.name) // Behandlung vergessen

// Korrekt wäre z. B.:
// findOrder(id).map(_.fold(_ => "unbekannt", _.name))

@main def futureEx1(): Unit =
  println(Await.result(describe(42), Duration.Inf))
