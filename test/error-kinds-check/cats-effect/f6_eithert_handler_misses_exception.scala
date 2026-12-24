//> using scala 3.10.1
//> using dep org.typelevel::cats-effect:3.7.1

// Entwicklerfehler F6: Falscher Handler, EitherT-Handler fängt die IO-Exception nicht (notes/typical-error-kinds.md)
// Frage: Kann der Fehler in CE 3.7.1 noch auftreten?
// Quelle: https://gist.github.com/djspiewak/ac72649347dc2ce3c384f996d3ea7a58
//
// Erwartet: kompiliert, handleErrorWith auf EitherT[IO, NotFound, *] behandelt nur den Left-Kanal (MonadError[_, NotFound]).
//           Die RuntimeException entkommt, statt "Ersatz" bricht das Programm ab. Runtime ohne Hinweis.
// Actual:   kompiliert ohne Warnung (braucht `import cats.syntax.all.*`, sonst fehlt handleErrorWith auf EitherT).
//           Runtime: `java.lang.RuntimeException: connection refused (order 1)` mit Stacktrace, Exit-Code 1,
//           Fallback "Ersatz" wird nie ausgegeben. Wie erwartet, entspricht dem Gist.
//           (scala-cli, Scala 3.10.1, ohne Flags, 2026-12-24)
// Strenge Flags (-Wall -Werror): keine Warnung, kompiliert.

package errorkinds.catseffect.f6

import cats.data.EitherT
import cats.effect.{IO, IOApp}
import cats.syntax.all.*

case class Order(id: Long, name: String)
case class NotFound(id: Long)

// Datenbank nicht erreichbar: Fehler im IO-Kanal, nicht im Left
def findOrder(id: Long): EitherT[IO, NotFound, Order] =
  EitherT.liftF(IO.raiseError(new RuntimeException(s"connection refused (order $id)")))

val fallback = Order(0, "Ersatz")

object F6 extends IOApp.Simple:
  def run: IO[Unit] =
    findOrder(1)
      .handleErrorWith(_ => EitherT.rightT[IO, NotFound](fallback)) // Fehler: greift nur Left, nicht die Exception
      .foldF(
        nf => IO.println(s"Bestellung nicht gefunden: ${nf.id}"),
        order => IO.println(s"Bestellung: ${order.name}")
      )
