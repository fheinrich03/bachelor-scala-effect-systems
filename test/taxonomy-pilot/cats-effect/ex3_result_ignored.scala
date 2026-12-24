//> using scala 3.10.1
//> using dep org.typelevel::cats-effect:3.7.1

// Szenario 3: Fehler steht im Typ (Either), Ergebnis wird ignoriert, das Programm macht einfach weiter.
// Frage: Kann ein Fehler, der im Typ steht, unbemerkt verloren gehen?
//
// Erwartet: kompiliert. Zur Runtime gibt es KEINEN Fehler: Der Left-Wert wird stillschweigend verworfen,
//           "bestellt" wird ausgegeben, obwohl die Bestellung nicht existiert.
//           Der Typ kündigt den Fehler an, er wird aber verschluckt. Passt in keine der drei Klassen (Frage für E2).
// Actual:   kompiliert. Runtime: kein Fehler, Ausgabe "bestellt". Der Left-Wert wurde verschluckt. Wie erwartet.
//           Folge: neue Klasse „still falsch“ (kein Absturz, falsches Ergebnis), vorläufig (E2).
//           Gegenprobe mit EitherT: ex3b_result_ignored_eithert.scala
//           (scala-cli, Scala 3.10.1, ohne zusätzliche Compiler-Flags, 2026-12-23)
// E3-Test (2026-12-24): mit -Wall (alle Warnungen, u. a. -Wvalue-discard, -Wnonunit-statement, -Wunused:all) keine Warnung.

package pilot.catseffect.ex3

import cats.effect.{IO, IOApp}

case class Order(id: Long, name: String)
case class NotFound(id: Long)

def findOrder(id: Long): IO[Either[NotFound, Order]] =
  IO.pure(if id == 1 then Right(Order(1, "Buch")) else Left(NotFound(id)))

object CeEx3 extends IOApp.Simple:
  def run: IO[Unit] =
    findOrder(42).flatMap(_ => IO.println("bestellt"))
