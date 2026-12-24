//> using scala 3.10.1
//> using dep io.getkyo::kyo-core:1.0.0-RC7

// Entwicklerfehler F5: Fehlerwert ignoriert (Fehler als normaler Wert statt `Abort`) (notes/typical-error-kinds.md)
// Frage: Kann der Fehler in Kyo 1.0.0-RC7 noch auftreten?
// Quelle: https://users.scala-lang.org/t/exploring-kyo-idiomatic-usage/12192 (Kyo 1.0 RC1: `Maybe` statt `Abort` wird als
//         normaler Wert durchgereicht); Belegstärke laut Notiz schwach, Entwicklerfehler „aus dem Pilot abgeleitet“.
//
// Fehler: `deleteOrder` liefert `Either[NotFound, Unit]`, `findOrder` liefert `Maybe[Order]` statt `Abort[NotFound]`.
//         Der Aufrufer verkettet mit `andThen` bzw. `_ <-` (nicht als Anweisung, das wäre F1) und ignoriert den Wert.
//
// Erwartet: kompiliert, auch mit -Wvalue-discard (kein Wert wird zu Unit verworfen, andThen und `_ <-` sind erlaubt).
//           Runtime: "gelöscht" und "geprüft", obwohl Bestellung 42 fehlt. Klasse: still falsch.
// Actual:   kompiliert ohne Warnung. Runtime: "Bestellung 42 gelöscht", "Bestellung 42 geprüft", exit 0. Wie erwartet.
//           (scala-cli, Scala 3.10.1, ohne Flags, 2026-12-24)
// Strenge Flags (-Wall -Werror): kompiliert, abgesehen vom Hinweis `@nowarn annotation does not suppress any warnings`;
//           ausgeblendet keine Warnung. README-Flags: keine Warnung, bleibt still falsch.
//           Nachprüfung Claude (2026-12-24): Der Hinweis `@nowarn annotation does not suppress any warnings` kommt von scala-cli
//           und bricht nicht ab ("Compiled project"); kein -Wconf zum Ausblenden nötig.

package errorkinds.kyo.f5

import kyo.*

case class Order(id: Long, name: String)
case class NotFound(id: Long)

val db = Map(1L -> Order(1, "Buch"))

// Fehler als normaler Rückgabewert statt Abort[NotFound]
def deleteOrder(id: Long): Either[NotFound, Unit] < Sync =
  Sync.defer(if db.contains(id) then Right(()) else Left(NotFound(id)))

def findOrder(id: Long): Maybe[Order] < Sync =
  Sync.defer(Maybe.fromOption(db.get(id)))

object F5 extends KyoApp:
  run {
    deleteOrder(42)
      .andThen(Console.printLine("Bestellung 42 gelöscht")) // FEHLER: Left(NotFound(42)) wird verworfen
      .andThen(
        for
          _ <- findOrder(42) // FEHLER: Absent wird verworfen
          _ <- Console.printLine("Bestellung 42 geprüft")
        yield ()
      )
  }
