//> using scala 3.10.1
//> using dep io.getkyo::kyo-core:1.0.0-RC7

// Entwicklerfehler F11: Ressource zu früh, doppelt oder gar nicht freigegeben (notes/typical-error-kinds.md)
// Frage: Kann der Fehler in Kyo 1.0.0-RC7 noch auftreten?
// Quelle: https://github.com/getkyo/kyo/blob/v1.0.0-RC7/kyo-core/README.md (Z. 339: „Only the returned value is covered. If the
//         acquire opens a socket and then a session, and is interrupted between them, the socket is the acquire's to clean up.
//         Split it into two `acquireRelease` calls“)
//
//   A Ein `acquireRelease` für Connection und Session, langsamer Session-Handshake (500 ms), `Async.timeout(200 ms)` unterbricht
//     zwischen den beiden Öffnungen. Der Release ist noch nicht registriert, die Connection wird nie geschlossen (Leck).
//   B Ressource außerhalb ihres Scope benutzt: `connection` macht `Scope.run` selbst, die Connection ist schon zu, wenn
//     `findOrderB` sie benutzt.
//
// Erwartet: kompiliert. A: "Connection geöffnet", Timeout, "Connection geschlossen" fehlt (auch nach 600 ms Wartezeit), still falsch.
//           B: "geöffnet", "geschlossen", dann SQLException „connection is closed“ beim Zugriff. Klasse: Runtime ohne Hinweis
//           (Typ `Connection < Async`, kein Scope mehr im Typ; Kyo kann nicht wissen, dass der Wert eine Ressource ist).
// Actual:   kompiliert ohne Warnung. Runtime A: "Connection geöffnet", "A: Failure(kyo.Timeout: Computation has timed out after 200.millis )",
//           kein "Connection geschlossen" (auch nicht nach 600 ms). B: "Connection geöffnet", "Connection geschlossen",
//           `Panic(java.sql.SQLException: connection is closed)` mit Stacktrace, exit 1. Wie erwartet.
//           Gegenprobe A mit zwei `acquireRelease` (Scratch-Kopie, nicht abgelegt): "Connection geschlossen" erscheint direkt nach dem Timeout.
//           (scala-cli, Scala 3.10.1, ohne Flags, 2026-12-24)
// Strenge Flags (-Wall -Werror): kompiliert, abgesehen vom Hinweis `@nowarn annotation does not suppress any warnings`;
//           ausgeblendet keine Warnung. README-Flags: keine Warnung.
//           Nachprüfung Claude (2026-12-24): Der Hinweis `@nowarn annotation does not suppress any warnings` kommt von scala-cli
//           und bricht nicht ab ("Compiled project"); kein -Wconf zum Ausblenden nötig.

package errorkinds.kyo.f11

import kyo.*

case class Order(id: Long, name: String)

class Connection:
  @volatile var open = true
  def query(id: Long): Order =
    if !open then throw new java.sql.SQLException("connection is closed")
    Order(id, "Buch")
  def close(): Unit = open = false

class Session(val conn: Connection)

def openConnection: Connection < Sync =
  Sync.defer { println("Connection geöffnet"); Connection() }

def closeConnection(c: Connection): Unit < Sync =
  Sync.defer { c.close(); println("Connection geschlossen") }

def openSession(c: Connection): Session < Async =
  Async.sleep(500.millis).andThen(Sync.defer { println("Session geöffnet"); Session(c) }) // langsamer Handshake

// Variante A: ein acquireRelease für zwei Ressourcen
def openAll: Session < (Scope & Async) =
  Scope.acquireRelease(
    openConnection.map(c => openSession(c)) // FEHLER: Connection und Session in einem acquire
  )(s => Sync.defer(println("Session geschlossen")).andThen(closeConnection(s.conn)))

// Korrekt: Scope.acquireRelease(openConnection)(closeConnection).map(c =>
//            Scope.acquireRelease(openSession(c))(_ => Sync.defer(println("Session geschlossen"))))

def findOrderA(id: Long): Order < (Async & Abort[Timeout]) =
  Async.timeout(200.millis)(Scope.run(openAll.map(s => s.conn.query(id))))

// Variante B: Ressource außerhalb ihres Scope benutzt
def connection: Connection < Async =
  Scope.run(Scope.acquireRelease(openConnection)(closeConnection)) // FEHLER: Scope schließt hier schon

def findOrderB(id: Long): Order < Async =
  connection.map(c => Sync.defer(c.query(id)))

object F11 extends KyoApp:
  run {
    for
      a <- Abort.run[Timeout](findOrderA(1))
      _ <- Console.printLine(s"A: ${a.toString}")
      _ <- Async.sleep(600.millis) // falls ein Release verspätet läuft, wäre er hier sichtbar
      _ <- Console.printLine("--- Variante B")
      b <- findOrderB(1)
      _ <- Console.printLine(s"B: ${b.toString}")
    yield ()
  }
