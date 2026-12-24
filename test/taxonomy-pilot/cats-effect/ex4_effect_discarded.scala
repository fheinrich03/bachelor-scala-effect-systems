//> using scala 3.10.1
//> using dep org.typelevel::cats-effect:3.7.1

// Szenario 4: Effekt als Anweisung hingeschrieben, Ergebnis nicht in die Kette eingebunden.
// Frage: Fällt auf, wenn ein Effekt (hier: Speichern) nie Teil des Programms wird?
//
// Erwartet: kompiliert. IO ist nur eine Beschreibung, save() wird nie ausgeführt, "gespeichert" fehlt. Still falsch.
// Actual:   kompiliert ohne Warnung. Runtime: nur "fertig". Wie erwartet.
//           (scala-cli, Scala 3.10.1, ohne zusätzliche Compiler-Flags, 2026-12-24)
// E3-Test (2026-12-24): mit -Wall Warnung `unused value of type cats.effect.IO[Unit]` (Zeile 20).

package pilot.catseffect.ex4

import cats.effect.{IO, IOApp}

def save(): IO[Unit] = IO.println("gespeichert")

object CeEx4 extends IOApp.Simple:
  def run: IO[Unit] =
    save() // Effekt als Anweisung, nicht mit flatMap / >> verkettet
    IO.println("fertig")
