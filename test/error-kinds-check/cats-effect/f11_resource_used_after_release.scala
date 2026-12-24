//> using scala 3.10.1
//> using dep org.typelevel::cats-effect:3.7.1

// Entwicklerfehler F11: Ressource zu früh freigegeben, nach use weiterverwendet (notes/typical-error-kinds.md)
// Frage: Kann der Fehler in CE 3.7.1 noch auftreten?
// Quelle: https://typelevel.org/cats-effect/docs/std/resource
//
// Erwartet: kompiliert. Nach use ist die Verbindung geschlossen, die Abfrage scheitert. Runtime ohne Hinweis.
// Actual:   kompiliert ohne Warnung. Runtime: "Verbindung geschlossen", dann `java.lang.IllegalStateException: connection is closed`,
//           Exit-Code 1. Wie erwartet, Fehler tritt auf. Ob es kracht, hängt an der Ressource: Eine echte JDBC-Verbindung
//           wirft SQLException, eine Ressource ohne Prüfung liefe still falsch weiter.
//           (scala-cli, Scala 3.10.1, ohne Flags, 2026-12-24)
// Strenge Flags (-Wall -Werror): keine Warnung, kompiliert.

package errorkinds.catseffect.f11

import cats.effect.{IO, IOApp, Ref, Resource}

case class Order(id: Long, name: String)

// Nachbildung einer DB-Verbindung: Abfrage auf geschlossener Verbindung scheitert wie bei JDBC
class Connection(open: Ref[IO, Boolean]):
  def findOrder(id: Long): IO[Order] =
    open.get.flatMap {
      case true  => IO.pure(Order(id, "Buch"))
      case false => IO.raiseError(new IllegalStateException("connection is closed"))
    }
  def close: IO[Unit] = open.set(false) >> IO.println("Verbindung geschlossen")

val connection: Resource[IO, Connection] =
  Resource.make(Ref[IO].of(true).map(Connection(_)))(_.close)

object F11 extends IOApp.Simple:
  def run: IO[Unit] =
    for
      conn  <- connection.use(c => IO.pure(c)) // Fehler: Ressource verlässt use, ist danach geschlossen
      order <- conn.findOrder(1)
      _     <- IO.println(s"Bestellung: ${order.name}")
    yield ()
