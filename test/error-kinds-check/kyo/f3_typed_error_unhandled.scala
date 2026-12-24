//> using scala 3.10.1
//> using dep io.getkyo::kyo-core:1.0.0-RC7

// Entwicklerfehler F3: Getypter Fehler nicht behandelt (notes/typical-error-kinds.md)
// Frage: Kann der Fehler in Kyo 1.0.0-RC7 noch auftreten?
// Quelle: https://github.com/getkyo/kyo/blob/v1.0.0-RC7/README.md (Z. 11: „an error path left unhandled does not compile“),
//         https://github.com/getkyo/kyo/blob/v1.0.0-RC7/kyo-core/README.md (Z. 99: „The `run` block accepts `A < (Async & Scope & Abort[Any])`“)
//
// Zwei Stellen:
//   A Funktion mit fester Signatur ohne Abort (`renameOrderFixed: Unit < Sync`, unten auskommentiert).
//   B Programmrand: `renameOrder` trägt `Abort[NotFound]` im Typ, `KyoApp.run` nimmt `Abort[Any]` an.
//
// Erwartet: A Compile-Fehler. B kompiliert, Runtime-Abbruch mit NotFound(42), "abgeschlossen" fehlt. Klasse: Runtime mit Typ-Hinweis.
// Actual:   A (separat geprüft): Compile-Fehler `Cannot lift Unit < kyo.Abort[NotFound] & kyo.Sync to the expected type (Unit < ?).
//             This may be due to an effect type mismatch.` (Kyo-Meldung, Verweis auf getkyo/kyo#903). Wie erwartet.
//           B: kompiliert ohne Warnung. Runtime: "Start", dann `Failure(kyo.KyoApp$FailureException: Uncaught error NotFound(42))`
//             und `Exception in thread "main" kyo.KyoApp$FailureException: Uncaught error NotFound(42)`, exit 1. Wie erwartet.
//           (scala-cli, Scala 3.10.1, ohne Flags, 2026-12-24)
// Strenge Flags (-Wall -Werror): B kompiliert, abgesehen vom Hinweis `@nowarn annotation does not suppress any warnings`;
//           ausgeblendet keine Warnung. README-Flags: keine Warnung. A ist mit allen Flag-Sätzen derselbe Compile-Fehler.
//           Nachprüfung Claude (2026-12-24): Der Hinweis `@nowarn annotation does not suppress any warnings` kommt von scala-cli
//           und bricht nicht ab ("Compiled project"); kein -Wconf zum Ausblenden nötig.

package errorkinds.kyo.f3

import kyo.*

case class Order(id: Long, name: String)
case class NotFound(id: Long)

def findOrder(id: Long): Order < Abort[NotFound] =
  if id == 1 then Order(1, "Buch") else Abort.fail(NotFound(id))

def saveOrder(order: Order): Unit < Sync =
  Console.printLine(s"saveOrder: Bestellung ${order.id} gespeichert")

// Variante A: feste Signatur verspricht „kein Fehler übrig“, Compile-Fehler (deshalb auskommentiert)
// def renameOrderFixed(id: Long, name: String): Unit < Sync =
//   findOrder(id).map(order => saveOrder(order.copy(name = name)))

def renameOrder(id: Long, name: String): Unit < (Abort[NotFound] & Sync) =
  findOrder(id).map(order => saveOrder(order.copy(name = name)))

// Variante B: Programmrand
object F3 extends KyoApp:
  run {
    Console.printLine("Start")
      .andThen(renameOrder(42, "Heft")) // FEHLER: Abort[NotFound] am Programmrand nicht behandelt
      .andThen(Console.printLine("Umbenennung abgeschlossen"))
  }
