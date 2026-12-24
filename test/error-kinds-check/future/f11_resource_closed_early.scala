//> using scala 3.10.1

// Entwicklerfehler F11: Ressource zu früh freigegeben (notes/typical-error-kinds.md)
// Frage: Kann der Fehler mit Future (Scala 3.10.1) auftreten?
// Quelle: Stack Overflow 20720708, https://stackoverflow.com/questions/20720708
//
// Erwartet: kompiliert. try/finally schließt die Verbindung, sobald der Future erzeugt ist, nicht wenn er fertig ist.
//           query läuft danach auf geschlossener Verbindung. Klasse: Runtime ohne Hinweis.
// Actual:   kompiliert ohne Warnung. Runtime: "Verbindung geschlossen", dann
//           `java.lang.IllegalStateException: connection is closed` aus Await.result. Wie erwartet: Runtime ohne Hinweis.
//           (Mit einem echten JDBC-Treiber hängt das Verhalten vom Treiber ab, hier simuliert.)
//           (scala-cli, Scala 3.10.1, ohne Flags, 2026-12-24)
// Strenge Flags (-Wall -Werror): keine Warnung, kompiliert.

package errorkinds.future.f11

import scala.concurrent.{Await, Future}
import scala.concurrent.ExecutionContext.Implicits.global
import scala.concurrent.duration.Duration

case class Order(id: Long, name: String)

class Connection:
  @volatile private var closed = false
  def query(id: Long): Order =
    Thread.sleep(100)
    if closed then throw IllegalStateException("connection is closed")
    Order(id, "Buch")
  def close(): Unit =
    closed = true
    println("Verbindung geschlossen")

def withConnection[A](use: Connection => Future[A]): Future[A] =
  val connection = Connection()
  try use(connection)
  finally connection.close() // Fehler: schließt, bevor der Future fertig ist

def findOrder(id: Long): Future[Order] = withConnection(c => Future(c.query(id)))

@main def futureF11(): Unit =
  val program = findOrder(1).map(order => println(s"gefunden: ${order.name}"))
  Await.result(program, Duration.Inf)
