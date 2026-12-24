//> using scala 3.10.1
//> using dep org.typelevel::cats-effect:3.7.1

// Entwicklerfehler F7: Fehler in nebenläufiger Arbeit nicht beobachtet (notes/typical-error-kinds.md)
// Frage: Kann der Fehler in CE 3.7.1 noch auftreten?
// Quelle: https://typelevel.org/cats-effect/docs/tutorial
//
// Erwartet: kompiliert, join liefert Outcome.Errored, das ignoriert wird. "gespeichert" erscheint trotz Fehler. Still falsch.
// Actual:   kompiliert ohne Warnung. Runtime: nur "gespeichert", Exit-Code 0, keine Fehlermeldung, kein Stacktrace. Wie erwartet.
//           (scala-cli, Scala 3.10.1, ohne Flags, 2026-12-24)
// Strenge Flags (-Wall -Werror): keine Warnung, kompiliert (`_ <- fiber.join` verwirft das Outcome ausdrücklich).

package errorkinds.catseffect.f7

import cats.effect.{IO, IOApp}

case class Order(id: Long, name: String)

def saveOrder(order: Order): IO[Unit] =
  IO.raiseError(new RuntimeException(s"insert failed: ${order.id}"))

object F7 extends IOApp.Simple:
  def run: IO[Unit] =
    for
      fiber <- saveOrder(Order(1, "Buch")).start
      _     <- fiber.join // Fehler: Outcome (Errored) wird ignoriert, statt joinWithNever / embedError
      _     <- IO.println("gespeichert")
    yield ()
