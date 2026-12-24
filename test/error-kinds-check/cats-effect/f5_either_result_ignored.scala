//> using scala 3.10.1
//> using dep org.typelevel::cats-effect:3.7.1

// Entwicklerfehler F5: Fehlerwert ignoriert, Either im IO verworfen (notes/typical-error-kinds.md)
// Frage: Kann der Fehler in CE 3.7.1 noch auftreten?
// Quelle: kein direkter Beleg (aus dem Pilot abgeleitet); indirekt https://underscore.io/blog/posts/2016/11/24/value-discard.html
//
// Erwartet: kompiliert, Left(Duplicate) wird verworfen, "gespeichert" erscheint trotzdem. Still falsch.
// Actual:   kompiliert ohne Warnung. Runtime: "gespeichert", Exit-Code 0, obwohl saveOrder Left(Duplicate(1)) liefert. Wie erwartet.
//           (scala-cli, Scala 3.10.1, ohne Flags, 2026-12-24)
// Strenge Flags (-Wall -Werror): keine Warnung, kompiliert (`>>` verwirft das Ergebnis ausdrücklich).

package errorkinds.catseffect.f5

import cats.effect.{IO, IOApp}

case class Order(id: Long, name: String)
case class Duplicate(id: Long)

def saveOrder(order: Order): IO[Either[Duplicate, Unit]] =
  IO.pure(if order.id == 1 then Left(Duplicate(order.id)) else Right(()))

object F5 extends IOApp.Simple:
  def run: IO[Unit] =
    saveOrder(Order(1, "Buch")) // Fehler: Either-Ergebnis wird von >> verworfen
      >> IO.println("gespeichert")
