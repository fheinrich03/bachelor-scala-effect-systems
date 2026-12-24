//> using scala 3.10.1
//> using dep org.typelevel::cats-effect:3.7.1

// Entwicklerfehler F10: Timeout greift nicht (notes/typical-error-kinds.md)
// Frage: Kann der Fehler in CE 3.7.1 noch auftreten?
// Quelle: https://typelevel.org/cats-effect/docs/faq
//
// Erwartet: kompiliert. TimeoutException erst nach 2 s statt nach 500 ms (IO.blocking ist uncancelable).
// Actual:   kompiliert ohne Warnung. Runtime: `Ergebnis: Right(Order(1,Buch)) nach ~2010 ms`, Exit-Code 0.
//           Überraschung: Es gibt gar KEINE TimeoutException, das Ergebnis kommt nach 2 s regulär zurück.
//           Passt zur Scaladoc von `timeout`: "If the source effect is uncancelable, a TimeoutException will never be raised."
//           Fehler tritt auf, still falsch (Timeout-Vertrag gebrochen, kein Absturz).
//           (scala-cli, Scala 3.10.1, ohne Flags, 2026-12-24)
// Strenge Flags (-Wall -Werror): keine Warnung, kompiliert. (Erste Fassung warnte nur wegen `$result` in einem Interpolator, E209 "interpolation uses toString",
//           nicht wegen des Fehlers; durch `${result.toString}` ersetzt.)

package errorkinds.catseffect.f10

import scala.concurrent.duration.*

import cats.effect.{IO, IOApp}

case class Order(id: Long, name: String)

// langsame Datenbankabfrage mit blockierendem Treiber
def findOrder(id: Long): IO[Order] =
  IO.blocking { Thread.sleep(2000); Order(id, "Buch") } // Fehler: IO.blocking ist nicht unterbrechbar (statt IO.interruptible)

object F10 extends IOApp.Simple:
  def run: IO[Unit] =
    for
      start  <- IO.monotonic
      result <- findOrder(1).timeout(500.millis).attempt
      end    <- IO.monotonic
      _      <- IO.println(s"Ergebnis: ${result.toString} nach ${(end - start).toMillis} ms (Timeout: 500 ms)")
    yield ()
