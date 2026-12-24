//> using scala 3.10.1
//> using dep org.typelevel::cats-effect:3.7.1

// Entwicklerfehler F2: Verschachtelter Effekt, map statt flatMap (notes/typical-error-kinds.md)
// Frage: Kann der Fehler in CE 3.7.1 noch auftreten?
// Quelle: https://afiore.github.io/website/blog/2020/02/15/discarding-io
//
// Erwartet: kompiliert, IO[IO[Unit]], der innere Effekt läuft nie. Still falsch.
// Actual:   kompiliert ohne Warnung, Ausgabe nur "fertig" (kein "gespeichert"), Exit-Code 0. Wie erwartet, Fehler tritt auf.
//           (scala-cli, Scala 3.10.1, ohne Flags, 2026-12-24)
// Strenge Flags (-Wall -Werror): keine Warnung, kompiliert. `>>` verwirft das innere IO ausdrücklich, -Wvalue-discard / -Wnonunit-statement greifen nicht.
//           Bleibt auch mit Flags still falsch.

package errorkinds.catseffect.f2

import cats.effect.{IO, IOApp}

case class Order(id: Long, name: String)

def findOrder(id: Long): IO[Order] = IO.pure(Order(id, "Buch"))
def saveOrder(order: Order): IO[Unit] = IO.println(s"gespeichert: ${order.id}")

object F2 extends IOApp.Simple:
  def run: IO[Unit] =
    findOrder(1).map(saveOrder) // Fehler: map statt flatMap, ergibt IO[IO[Unit]]
      >> IO.println("fertig")
