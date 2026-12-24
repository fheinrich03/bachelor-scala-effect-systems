//> using scala 3.10.1
//> using dep io.getkyo::kyo-core:1.0.0-RC7

// Entwicklerfehler F7: Fehler in nebenläufiger Arbeit nicht beobachtet (Fiber, Fire-and-forget) (notes/typical-error-kinds.md)
// Frage: Kann der Fehler in Kyo 1.0.0-RC7 noch auftreten?
// Quelle: https://github.com/getkyo/kyo/blob/v1.0.0-RC7/kyo-core/README.md (Z. 231: „`Fiber.initUnscoped` skips scope management …
//         A leaked unscoped fiber is a resource leak in practice.“)
//
// Fehler: `placeOrder` startet Bestätigungsmail und Statistik mit `Fiber.initUnscoped` und verwirft die Fibers mit `andThen`.
//         Die Mail scheitert mit getyptem `MailError`, die Statistik mit einer Exception. Niemand ruft `get`/`getResult`.
//
// Erwartet: kompiliert (der Rückgabetyp `Unit < Async` verliert `Abort[MailError]`, weil die Fiber ein Wert ist).
//           Runtime: beide Fehler gehen verloren, Programm endet normal. Klasse: still falsch.
// Actual:   kompiliert ohne Warnung. Runtime: "gespeichert", "Bestellung angelegt, Bestätigung unterwegs", "Programmende", exit 0.
//           Kyo gibt für die gescheiterten Fibers nichts aus (weder stdout noch stderr), obwohl sie 400 ms vor Programmende scheitern.
//           Wie erwartet. (scala-cli, Scala 3.10.1, ohne Flags, 2026-12-24)
// Strenge Flags (-Wall -Werror): kompiliert, abgesehen vom Hinweis `@nowarn annotation does not suppress any warnings`;
//           ausgeblendet keine Warnung. README-Flags: keine Warnung (andThen verwirft den Fiber-Wert erlaubt).
//           Nachprüfung Claude (2026-12-24): Der Hinweis `@nowarn annotation does not suppress any warnings` kommt von scala-cli
//           und bricht nicht ab ("Compiled project"); kein -Wconf zum Ausblenden nötig.

package errorkinds.kyo.f7

import kyo.*

case class Order(id: Long, name: String)
case class MailError(orderId: Long)

def saveOrder(order: Order): Unit < Sync =
  Console.printLine(s"saveOrder: Bestellung ${order.id} gespeichert")

def sendConfirmation(order: Order): Unit < (Async & Abort[MailError]) =
  Async.sleep(100.millis).andThen(Abort.fail(MailError(order.id)))

def updateStatistics(order: Order): Unit < Async =
  Async.sleep(100.millis).andThen(Sync.defer(throw new IllegalStateException(s"stats: Bestellung ${order.id}")))

def placeOrder(order: Order): Unit < Async =
  saveOrder(order)
    .andThen(Fiber.initUnscoped(sendConfirmation(order))) // FEHLER: Fiber wird nie beobachtet, MailError geht verloren
    .andThen(Fiber.initUnscoped(updateStatistics(order))) // FEHLER: dito, mit Exception
    .andThen(Console.printLine("placeOrder: Bestellung angelegt, Bestätigung unterwegs"))

object F7 extends KyoApp:
  run {
    placeOrder(Order(1, "Buch"))
      .andThen(Async.sleep(500.millis)) // Fibers haben Zeit zu scheitern
      .andThen(Console.printLine("Programmende"))
  }
