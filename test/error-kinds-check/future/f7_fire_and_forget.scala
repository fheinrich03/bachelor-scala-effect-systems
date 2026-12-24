//> using scala 3.10.1

// Entwicklerfehler F7: Fehler in nebenläufiger Arbeit nicht beobachtet, Fire-and-forget (notes/typical-error-kinds.md)
// Frage: Kann der Fehler mit Future (Scala 3.10.1) auftreten?
// Quelle: https://docs.scala-lang.org/overviews/core/futures.html („only called if the future is completed successfully“)
//
// Erwartet: kompiliert. writeAuditLog scheitert, foreach läuft nur bei Erfolg, der Fehler wird nirgends gemeldet.
//           Klasse: still falsch (Audit-Log fehlt, keine Meldung).
// Actual:   kompiliert ohne Warnung. Runtime: "gespeichert: Buch", "Bestellung abgeschlossen", kein
//           "Audit-Log geschrieben" und keine Fehlermeldung (auch nicht vom ExecutionContext-Reporter, weil die
//           Exception im Future steckt, nicht im Callback). Wie erwartet: still falsch.
//           (scala-cli, Scala 3.10.1, ohne Flags, 2026-12-24)
// Strenge Flags (-Wall -Werror): keine Warnung, kompiliert (foreach liefert Unit, nichts wird verworfen).

package errorkinds.future.f7

import scala.concurrent.{Await, Future}
import scala.concurrent.ExecutionContext.Implicits.global
import scala.concurrent.duration.Duration

case class Order(id: Long, name: String)

def saveOrder(order: Order): Future[Unit] = Future(println(s"gespeichert: ${order.name}"))

def writeAuditLog(order: Order): Future[Unit] =
  Future(throw IllegalStateException(s"audit log for ${order.id} not writable"))

@main def futureF7(): Unit =
  val order = Order(1, "Buch")
  val program = saveOrder(order).map { _ =>
    writeAuditLog(order).foreach(_ => println("Audit-Log geschrieben")) // Fehler: foreach läuft nur bei Erfolg
    println("Bestellung abgeschlossen")
  }
  Await.result(program, Duration.Inf)
  Thread.sleep(500) // Zeit für das Audit-Log, damit ein Fehler sichtbar wäre
