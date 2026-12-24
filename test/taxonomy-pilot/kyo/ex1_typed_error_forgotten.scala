//> using scala 3.10.1
//> using dep io.getkyo::kyo-core:1.0.0-RC7

// Szenario 1: Fehler steht im Typ, Behandlung vergessen.
// Frage: Zwingt der Typ dazu, einen Fehler zu behandeln, der im Typ steht?
// Die Signatur von `describe` ist vorher festgelegt: Sie verspricht, dass kein Fehler übrig bleibt (nur Sync).
//
// Erwartet: Compile-Fehler. `findOrder` liefert `Order < Abort[NotFound]`, `describe` darf aber nur Sync enthalten.
//           Klasse: Compile-Time.
// Actual:   Compile-Fehler [E007] Type Mismatch in Zeile 24: Found `String < Abort[NotFound]`, Required `String < Sync`. Wie erwartet.
//           (scala-cli, Scala 3.10.1, ohne zusätzliche Compiler-Flags, 2026-12-23)

package pilot.kyo.ex1

import kyo.*

case class Order(id: Long, name: String)
case class NotFound(id: Long)

def findOrder(id: Long): Order < Abort[NotFound] =
  if id == 1 then Order(1, "Buch") else Abort.fail(NotFound(id))

def describe(id: Long): String < Sync =
  findOrder(id).map(_.name) // Behandlung vergessen

// Korrekt wäre z. B.:
// Abort.recover[NotFound](_ => "unbekannt")(findOrder(id).map(_.name))
// oder explizit
// Abort.run[NotFound](findOrder(id).map(_.name)).map {
  //   case Result.Success(name) => name
  //   case Result.Failure(e)    => s"unbekannt: ${e.id}"
  //   case Result.Panic(t)      => s"Panic: $t"  // unerwartete Exception
  // }

object KyoEx1 extends KyoApp:
  run(describe(42))
