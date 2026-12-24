//> using scala 3.10.1
//> using dep io.getkyo::kyo-core:1.0.0-RC7

// Entwicklerfehler F2: Verschachtelter Effekt (`map` statt `flatMap`, `yield` eines Effekts) (notes/typical-error-kinds.md)
// Frage: Kann der Fehler in Kyo 1.0.0-RC7 noch auftreten?
// Quelle: https://github.com/getkyo/kyo/blob/v1.0.0-RC7/kyo-kernel/README.md (Z. 60: „`map` and `flatMap` are the same operation“;
//         Z. 77: „Lifting a computation into another computation is refused, and the fix is `.flatten`“;
//         Z. 79–91: in generischen Funktionen kann CanLift den Typ nicht prüfen, dort entsteht doch eine Verschachtelung)
//
// Drei Formen:
//   A `yield saveOrder(...)` / `map(saveOrder)`: Bei CE/Future der klassische Fehler, in Kyo kein Fehler,
//     weil `map` die Funktion `A => B < S2` annimmt und flach macht.
//   B Verschachtelter Typ an konkreter Stelle, z. B. `(Unit < Sync) < Abort[NotFound]`: laut README beim Kompilieren abgelehnt.
//   C Generische Hilfsfunktion `audited[A](result: A): A < Sync`: dort greift CanLift nicht, der Aufrufer bekommt
//     `(Unit < Sync) < ...` und verwirft den inneren Effekt mit `andThen` (ohne `.flatten`).
//
// Erwartet: A läuft korrekt ("gespeichert"). B Compile-Fehler. C kompiliert, "gespeichert" fehlt, still falsch.
// Actual:   A: "saveOrder: Bestellung 1 gespeichert", also korrekt, der Fehler ist in Kyo kein Fehler.
//           B (unten auskommentiert, separat geprüft): Compile-Fehler [E007] Type Mismatch,
//             Found `Unit < kyo.Sync`, Required `Unit < kyo.Sync < kyo.Abort[NotFound]`.
//             Ebenso `def nested(o: Order): (Unit < Sync) < Sync = saveOrder(o)`: Found `Unit < kyo.Sync`, Required `Unit < kyo.Sync < kyo.Sync`.
//           C: kompiliert ohne Warnung. Runtime: "audit: Aufruf protokolliert", "markShippedC: fertig", kein "gespeichert", exit 0.
//           (scala-cli, Scala 3.10.1, ohne Flags, 2026-12-24)
// Strenge Flags (-Wall -Werror): A und C kompilieren ohne Warnung (nur der Hinweis `@nowarn annotation does not suppress any
//           warnings`, siehe unten). README-Flags: keine Warnung, C bleibt still falsch.
//           Nachprüfung Claude (2026-12-24): Der @nowarn-Hinweis bricht nicht ab ("Compiled project"); kein -Wconf nötig.
//           B ist mit allen Flag-Sätzen derselbe Compile-Fehler.

package errorkinds.kyo.f2

import kyo.*

case class Order(id: Long, name: String)
case class NotFound(id: Long)

def findOrder(id: Long): Order < Abort[NotFound] =
  if id == 1 then Order(1, "Buch") else Abort.fail(NotFound(id))

def saveOrder(order: Order): Unit < Sync =
  Console.printLine(s"saveOrder: Bestellung ${order.id} gespeichert")

// Variante A: yield eines Effekts (in CE/Future ergäbe das IO[IO[Unit]])
def markShippedA(id: Long): Unit < (Abort[NotFound] & Sync) =
  for order <- findOrder(id)
  yield saveOrder(order.copy(name = order.name + " (versandt)")) // "Fehler" aus CE/Future, in Kyo korrekt

// Variante B: konkreter verschachtelter Typ, wird abgelehnt (Compile-Fehler, deshalb auskommentiert)
// def markShippedB(id: Long): (Unit < Sync) < Abort[NotFound] =
//   findOrder(id).map(order => saveOrder(order))

// Variante C: generische Hilfsfunktion, in der CanLift den Typ nicht sieht
def audited[A](result: A): A < Sync =
  Console.printLine("audit: Aufruf protokolliert").andThen(result)

def markShippedC(id: Long): Unit < (Abort[NotFound] & Sync) =
  findOrder(id)
    .map(order => audited(saveOrder(order))) // ergibt (Unit < Sync) < (Abort[NotFound] & Sync)
    .andThen(Console.printLine("markShippedC: fertig")) // FEHLER: innerer Effekt verworfen, `.flatten` fehlt

object F2 extends KyoApp:
  run {
    Console.printLine("--- Variante A")
      .andThen(markShippedA(1))
      .andThen(Console.printLine("--- Variante C"))
      .andThen(markShippedC(1))
  }
