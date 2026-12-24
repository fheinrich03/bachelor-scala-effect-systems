//> using scala 3.10.1
//> using dep io.getkyo::kyo-core:1.0.0-RC7

// Szenario 4: Effekt als Anweisung hingeschrieben, Ergebnis nicht in die Kette eingebunden.
// Frage: Fällt auf, wenn ein Effekt (hier: Speichern) nie Teil des Programms wird?
//
// Erwartet: kompiliert. `Unit < Sync` ist nur eine Beschreibung, save() wird nie ausgeführt. Still falsch.
// Actual:   kompiliert ohne Warnung. Runtime: nur "fertig". Wie erwartet.
//           (scala-cli, Scala 3.10.1, ohne zusätzliche Compiler-Flags, 2026-12-24)
// E3-Test (2026-12-24): mit -Wall Warnung `unused value of type Unit < kyo.Sync` (Zeile 20).

package pilot.kyo.ex4

import kyo.*

def save(): Unit < Sync = Console.printLine("gespeichert")

object KyoEx4 extends KyoApp:
  run {
    save() // Effekt als Anweisung, nicht mit andThen / map verkettet
    Console.printLine("fertig")
  }
