//> using scala 3.10.1
//> using dep org.typelevel::cats-effect:3.7.1

// Entwicklerfehler F3: Getypter Fehler nicht behandelt (notes/typical-error-kinds.md)
// Frage: Kann der Fehler in CE 3.7.1 noch auftreten?
// Quelle: https://typelevel.org/cats/datatypes/eithert.html (Aufwand der Behandlung; kein direkter CE-Beleg, siehe Notiz)
//
// Erwartet: Compile-Fehler, EitherT[IO, NotFound, String] passt nicht zu IO[String]. Compile-Time.
// Actual:   Compile-Fehler [E007] Zeile 25: `Found: EitherT[IO, NotFound, String], Required: IO[String]`. Wie erwartet.
//           Der Fehler lässt sich in CE nicht unbemerkt einbauen, solange die Signatur ohne Fehlertyp festliegt (wie Pilot ex1).
//           (scala-cli, Scala 3.10.1, ohne Flags, 2026-12-24)
// Strenge Flags (-Wall -Werror): derselbe Compile-Fehler, keine zusätzliche Warnung.

package errorkinds.catseffect.f3

import cats.data.EitherT
import cats.effect.{IO, IOApp}

case class Order(id: Long, name: String)
case class NotFound(id: Long)

def findOrder(id: Long): EitherT[IO, NotFound, Order] =
  EitherT.fromEither[IO](if id == 1 then Right(Order(1, "Buch")) else Left(NotFound(id)))

// Signatur vorher festgelegt: IO[String], kein Fehler im Typ
def describe(id: Long): IO[String] =
  findOrder(id).map(_.name) // Fehler: NotFound nicht behandelt (kein fold / getOrElse)

object F3 extends IOApp.Simple:
  def run: IO[Unit] = describe(42).flatMap(IO.println)
