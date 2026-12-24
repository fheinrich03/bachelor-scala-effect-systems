//> using scala 3.10.1
//> using dep io.getkyo::kyo-core:1.0.0-RC7

// Entwicklerfehler F1: Effekt verworfen (als Anweisung, nicht verkettet) (notes/typical-error-kinds.md)
// Frage: Kann der Fehler in Kyo 1.0.0-RC7 noch auftreten?
// Quelle: https://github.com/getkyo/kyo/blob/v1.0.0-RC7/README.md (Z. 50: Flags „required“, fangen „silently discarded effects“)
//
// Erwartet: kompiliert ohne Flags. `saveOrder(order)` ist nur eine Beschreibung und wird nie Teil des Programms.
//           Runtime: nur "angelegt", kein "gespeichert". Klasse ohne Flags: still falsch.
// Actual:   kompiliert ohne Warnung. Runtime: nur "placeOrder: Bestellung 1 angelegt", exit 0. Wie erwartet.
//           (scala-cli, Scala 3.10.1, ohne Flags, 2026-12-24)
// Strenge Flags (-Wall -Werror): Compile-Fehler, Warnung [E176] `unused value of type Unit < kyo.Sync` in Zeile 25.
//           README-Flags (-Wvalue-discard -Wnonunit-statement -Wconf:...:error): dieselbe Meldung als Error. Klasse mit Flags: Compile-Time.

package errorkinds.kyo.f1

import kyo.*

case class Order(id: Long, name: String)

def saveOrder(order: Order): Unit < Sync =
  Console.printLine(s"saveOrder: Bestellung ${order.id} gespeichert")

def placeOrder(order: Order): Unit < Sync =
  saveOrder(order) // FEHLER: Effekt als Anweisung, nicht mit andThen / map verkettet
  Console.printLine(s"placeOrder: Bestellung ${order.id} angelegt")

// Korrekt: saveOrder(order).andThen(Console.printLine(...))

object F1 extends KyoApp:
  run(placeOrder(Order(1, "Buch")))
