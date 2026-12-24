// Programmrand-Test (2026-12-24, Claude). Ausführen: scala-cli run test/program-boundary-check/ce-ioapp
// Ergebnis: kompiliert nicht: Found EitherT[IO, NotFound, Unit], Required IO[Unit] (Compile-Time)
// Vergleich: Kyo-README (v1.0.0-RC7, Z. 11) „an error path left unhandled does not compile“;
// kyo-core/README.md (RC7): „The run block accepts A < (Async & Scope & Abort[Any])“.
//> using scala 3.10.1
//> using dep org.typelevel::cats-effect:3.7.1
package ceapp

import cats.data.EitherT
import cats.effect.{IO, IOApp}

case class NotFound(id: Int)
def findOrder(id: Int): EitherT[IO, NotFound, String] = EitherT.leftT(NotFound(id))

object Main extends IOApp.Simple:
  def run: IO[Unit] =
    findOrder(42).semiflatMap(o => IO.println(s"Bestellung: $o"))
