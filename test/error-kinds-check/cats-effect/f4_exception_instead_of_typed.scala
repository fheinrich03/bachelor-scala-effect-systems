//> using scala 3.10.1
//> using dep org.typelevel::cats-effect:3.7.1

// Entwicklerfehler F4: Fehler als Exception statt im Typ (notes/typical-error-kinds.md)
// Frage: Kann der Fehler in CE 3.7.1 noch auftreten?
// Quelle: https://stackoverflow.com/questions/54677385
//
// Erwartet: kompiliert, IO.map fängt die Exception und macht daraus einen IO-Fehler. Der Left-Zweig wird nie erreicht,
//           das Programm bricht mit Stacktrace ab. Runtime ohne Hinweis im Typ (IO[Either[NotFound, Order]] verspricht Left).
// Actual:   kompiliert ohne Warnung. Runtime: `java.util.NoSuchElementException: order 42` mit Stacktrace, Exit-Code 1,
//           "Bestellung nicht gefunden" erscheint nicht. Wie erwartet, Fehler tritt auf.
//           (scala-cli, Scala 3.10.1, ohne Flags, 2026-12-24)
// Strenge Flags (-Wall -Werror): keine Warnung, kompiliert.

package errorkinds.catseffect.f4

import cats.effect.{IO, IOApp}

case class Order(id: Long, name: String)
case class NotFound(id: Long)

def loadRow(id: Long): IO[Option[Order]] =
  IO.pure(if id == 1 then Some(Order(1, "Buch")) else None)

// Vertrag: "nicht gefunden" steht im Typ (Left)
def findOrder(id: Long): IO[Either[NotFound, Order]] =
  loadRow(id).map {
    case Some(order) => Right(order)
    case None        => throw new NoSuchElementException(s"order $id") // Fehler: throw statt Left(NotFound(id))
  }

object F4 extends IOApp.Simple:
  def run: IO[Unit] =
    findOrder(42).flatMap {
      case Right(order) => IO.println(s"gefunden: ${order.name}")
      case Left(nf)     => IO.println(s"Bestellung nicht gefunden: ${nf.id}") // wird nie erreicht
    }
