//> using scala 3.10.1

// Szenario 3: Fehler steht im Typ (Either), Ergebnis wird ignoriert, das Programm macht einfach weiter.
// Frage: Kann ein Fehler, der im Typ steht, unbemerkt verloren gehen?
//
// Erwartet: kompiliert. Zur Runtime gibt es KEINEN Fehler: Der Left-Wert wird verworfen,
//           "bestellt" wird ausgegeben, obwohl die Bestellung nicht existiert. Wie CE ex3.
//           Klasse: still falsch (vorläufig, E2).
// Actual:   kompiliert. Runtime: kein Fehler, Ausgabe "bestellt". Der Left-Wert wurde verschluckt. Wie erwartet.
//           (scala-cli, Scala 3.10.1, ohne zusätzliche Compiler-Flags, 2026-12-24)
// E3-Test:  mit -Wall (alle Warnungen, u. a. -Wvalue-discard, -Wnonunit-statement, -Wunused:all) keine Warnung.

package pilot.future.ex3

import scala.concurrent.{Await, Future}
import scala.concurrent.ExecutionContext.Implicits.global
import scala.concurrent.duration.Duration

case class Order(id: Long, name: String)
case class NotFound(id: Long)

def findOrder(id: Long): Future[Either[NotFound, Order]] =
  Future(if id == 1 then Right(Order(1, "Buch")) else Left(NotFound(id)))

@main def futureEx3(): Unit =
  val program = findOrder(42).flatMap(_ => Future(println("bestellt")))
  Await.result(program, Duration.Inf)
