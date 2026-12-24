//> using scala 3.10.1
//> using dep io.getkyo::kyo-core:1.0.0-RC7

// Entwicklerfehler F10: Timeout greift nicht (notes/typical-error-kinds.md)
// Frage: Kann der Fehler in Kyo 1.0.0-RC7 noch auftreten?
// Quelle: https://github.com/getkyo/kyo/blob/v1.0.0-RC7/kyo-core/README.md (Z. 133: „`Async.race` completes only on a successful
//         computation … it waits indefinitely for a success.“; Z. 61: „An infinite duration disables `Async.timeout`“)
//
// Die Datenbank braucht 1500 ms (endlich, damit das Programm nicht hängt). Gewünscht ist ein Abbruch nach 200 ms.
//   A Selbst gebauter Timeout: `Async.race(findOrder, sleep(200ms) andThen Abort.fail(DbTimeout))`. `race` wartet auf den
//     ersten Erfolg, der scheiternde Timer-Zweig zählt nicht (richtig wäre `Async.raceFirst` oder `Async.timeout`).
//   B `Async.timeout(config.timeout)` mit Default `Duration.Infinity` in der Konfiguration: Timeout abgeschaltet.
//
// Erwartet: kompiliert, beide Typen enthalten `Abort[DbTimeout]` bzw. `Abort[Timeout]` (Typ kündigt einen Timeout an).
//           Runtime: beide liefern nach ca. 1500 ms die Bestellung statt nach 200 ms abzubrechen.
//           Klasse: still falsch (kein Absturz, Ergebnis kommt zu spät; ist die Frist Teil der Spezifikation, ist es falsch).
//           Hinge die Datenbank ganz, würde das Programm ewig warten.
// Actual:   kompiliert ohne Warnung. Runtime: "A race: Order(1,Buch) nach 1508 ms" bzw. 1516 ms, "B timeout: Order(1,Buch) nach 1505 ms" bzw. 1506 ms (zwei Läufe), exit 0.
//           Wie erwartet. (scala-cli, Scala 3.10.1, ohne Flags, 2026-12-24)
// Strenge Flags (-Wall -Werror): kompiliert, abgesehen vom Hinweis `@nowarn annotation does not suppress any warnings`;
//           ausgeblendet keine Warnung. README-Flags: keine Warnung.
//           Nachprüfung Claude (2026-12-24): Der Hinweis `@nowarn annotation does not suppress any warnings` kommt von scala-cli
//           und bricht nicht ab ("Compiled project"); kein -Wconf zum Ausblenden nötig.

package errorkinds.kyo.f10

import kyo.*

case class Order(id: Long, name: String)
case class DbTimeout(after: Duration)
case class DbConfig(timeout: Duration = Duration.Infinity)

def findOrder(id: Long): Order < Async =
  Async.sleep(1500.millis).andThen(Order(id, "Buch")) // langsame Datenbank

// Variante A: selbst gebauter Timeout mit Async.race
def findWithTimeoutA(id: Long): Order < (Async & Abort[DbTimeout]) =
  Async.race(
    findOrder(id),
    Async.sleep(200.millis).andThen(Abort.fail(DbTimeout(200.millis))) // FEHLER: race wartet auf Erfolg, nicht auf den ersten Abschluss
  )

// Variante B: Async.timeout mit unendlicher Dauer aus der Konfiguration
def findWithTimeoutB(id: Long, config: DbConfig): Order < (Async & Abort[Timeout]) =
  Async.timeout(config.timeout)(findOrder(id)) // FEHLER: Default Duration.Infinity schaltet den Timeout ab

def timed[A, S](label: String)(v: => A < S): Unit < (S & Sync & Abort[Any]) =
  for
    start  <- Clock.nowMonotonic
    result <- Abort.run[Any](v)
    end    <- Clock.nowMonotonic
    _      <- Console.printLine(s"$label: ${result.toString} nach ${end.toMillis - start.toMillis} ms (gewünscht: Abbruch nach 200 ms)")
  yield ()

object F10 extends KyoApp:
  run {
    timed("A race")(findWithTimeoutA(1))
      .andThen(timed("B timeout")(findWithTimeoutB(1, DbConfig())))
  }
