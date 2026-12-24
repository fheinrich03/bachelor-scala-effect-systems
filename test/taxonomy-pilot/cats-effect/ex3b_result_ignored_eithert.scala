//> using scala 3.10.1
//> using dep org.typelevel::cats-effect:3.7.1

// Szenario 3b: wie Szenario 3, aber der Fehler wird mit EitherT statt mit Either im IO kodiert.
// Frage: Geht der Fehler auch mit EitherT unbemerkt verloren, oder kürzt EitherT ab wie Abort in Kyo?
//
// Erwartet: kompiliert. "bestellt" wird NICHT ausgegeben, weil EitherT bei Left abkürzt.
//           Am Programmrand wird der Fehler mit foldF behandelt (Fehlermeldung statt "bestellt").
// Actual:   kompiliert. Runtime: Ausgabe "Bestellung nicht gefunden: 42", "bestellt" erscheint nicht. Wie erwartet.
//           (scala-cli, Scala 3.10.1, ohne zusätzliche Compiler-Flags, 2026-12-24)
// Verlauf:  Erste Fassung endete mit `.value.void`. Das verwirft den Fehler ausdrücklich (keine Ausgabe, Exit-Code 0)
//           und ist eine Behandlung, nur eine schlechte. Ohne jede Behandlung bricht das Kompilieren ab
//           (Found: EitherT[IO, NotFound, Unit], Required: IO[Unit]), also wie ex1: Compile-Time. Kein neuer Fall (E2.3).
//           foldF: cats-core 2.13.0, cats/data/EitherT.scala.
// E3-Test (2026-12-24): mit -Wall (alle Warnungen, u. a. -Wvalue-discard, -Wnonunit-statement, -Wunused:all) keine Warnung.

package pilot.catseffect.ex3b

import cats.data.EitherT
import cats.effect.{IO, IOApp}

case class Order(id: Long, name: String)
case class NotFound(id: Long)

def findOrder(id: Long): EitherT[IO, NotFound, Order] =
  EitherT.fromEither[IO](if id == 1 then Right(Order(1, "Buch")) else Left(NotFound(id)))

object CeEx3b extends IOApp.Simple:
  def run: IO[Unit] =
    findOrder(42)
      .flatMap(_ => EitherT.liftF(IO.println("bestellt")))
      .foldF(e => IO.println(s"Bestellung nicht gefunden: ${e.id}"), _ => IO.unit)
