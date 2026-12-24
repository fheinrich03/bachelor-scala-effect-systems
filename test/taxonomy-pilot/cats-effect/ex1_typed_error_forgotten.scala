//> using scala 3.10.1
//> using dep org.typelevel::cats-effect:3.7.1

// Szenario 1: Fehler steht im Typ (Either), Behandlung vergessen.
// Frage: Zwingt der Typ dazu, einen Fehler zu behandeln, der im Typ steht?
// Die Signatur von `describe` ist vorher festgelegt: IO[String], also kein Fehler im Typ.
//
// Erwartet: Compile-Fehler. Im IO steckt ein Either, `.name` gibt es auf Either nicht.
//           Klasse: Compile-Time.
// Actual:   Compile-Fehler [E008] in Zeile 24: `value name is not a member of Either[NotFound, Order]`. Wie erwartet.
//           (scala-cli, Scala 3.10.1, ohne zusätzliche Compiler-Flags, 2026-12-23)

package pilot.catseffect.ex1

import cats.effect.{IO, IOApp}

case class Order(id: Long, name: String)
case class NotFound(id: Long)

def findOrder(id: Long): IO[Either[NotFound, Order]] =
  IO.pure(if id == 1 then Right(Order(1, "Buch")) else Left(NotFound(id)))

def describe(id: Long): IO[String] =
  findOrder(id).map(_.name) // Behandlung vergessen

// Korrekt wäre z. B.:
// findOrder(id).map(_.fold(_ => "unbekannt", _.name))

object CeEx1 extends IOApp.Simple:
  def run: IO[Unit] = describe(42).flatMap(IO.println)
