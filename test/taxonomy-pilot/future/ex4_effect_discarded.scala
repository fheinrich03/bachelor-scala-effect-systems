//> using scala 3.10.1

// Szenario 4: Effekt als Anweisung hingeschrieben, Ergebnis nicht in die Kette eingebunden.
// Frage: Fällt auf, wenn ein Effekt (hier: Speichern) nie Teil des Programms wird?
//
// Erwartet: kompiliert. Ein Future startet sofort, save() läuft also, wird aber nicht abgewartet.
//           Ob "gespeichert" erscheint, hängt vom Timing ab. Fehler in save() gingen verloren.
// Actual:   kompiliert ohne Warnung. Runtime (3 Läufe): "fertig gespeichert", "gespeichert fertig", "fertig gespeichert".
//           save() läuft also, aber unkontrolliert neben dem Rest. Klasse offen (E2).
//           (scala-cli, Scala 3.10.1, ohne zusätzliche Compiler-Flags, 2026-12-24)
// E3-Test (2026-12-24): mit -Wall Warnung `unused value of type scala.concurrent.Future[Unit]` (Zeile 20).

package pilot.future.ex4

import scala.concurrent.{Await, Future}
import scala.concurrent.ExecutionContext.Implicits.global
import scala.concurrent.duration.Duration

def save(): Future[Unit] = Future(println("gespeichert"))

@main def futureEx4(): Unit =
  val program =
    save() // Effekt als Anweisung, nicht mit flatMap verkettet
    Future(println("fertig"))
  Await.result(program, Duration.Inf)
