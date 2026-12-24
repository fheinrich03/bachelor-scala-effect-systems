//> using scala 3.10.1
//> using dep org.typelevel::cats-effect:3.7.1

// Entwicklerfehler F1: Effekt verworfen (notes/typical-error-kinds.md)
// Frage: Kann der Fehler in CE 3.7.1 noch auftreten?
// Quelle: https://typelevel.org/cats-effect/docs/faq
//
// Erwartet: kompiliert, saveOrder wird nie Teil des Programms, nur "fertig". Still falsch.
// Actual:   kompiliert ohne Warnung, Ausgabe nur "fertig", Exit-Code 0. Wie erwartet, Fehler tritt auf.
//           (scala-cli, Scala 3.10.1, ohne Flags, 2026-12-24)
// Strenge Flags (-Wall -Werror): Abbruch: [E176] `unused value of type cats.effect.IO[Unit]` (Zeile 23). Mit Flags also Compile-Time.

package errorkinds.catseffect.f1

import cats.effect.{IO, IOApp}

case class Order(id: Long, name: String)

def saveOrder(order: Order): IO[Unit] = IO.println(s"gespeichert: ${order.id}")

object F1 extends IOApp.Simple:
  def run: IO[Unit] =
    val order = Order(1, "Buch")
    saveOrder(order) // Fehler: Anweisung statt >> / flatMap
    IO.println("fertig")
