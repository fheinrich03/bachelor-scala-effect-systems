//> using scala 3.10.1
//> using dep io.getkyo::kyo-core:1.0.0-RC7

// Szenario 3: Fehler steht im Typ, Ergebnis wird ignoriert, das Programm macht einfach weiter.
// Frage: Kann ein Fehler, der im Typ steht, unbemerkt verloren gehen?
//
// Erwartet: kompiliert, denn KyoApp.run nimmt `Abort[Any]` an (KyoApp.scala, Tag v1.0.0-RC7).
//           Zur Runtime bricht das Programm mit NotFound(42) ab, "bestellt" wird nicht ausgegeben,
//           weil Abort den Rest überspringt. Der Typ kündigt den Fehler an. Klasse: Runtime mit Typ-Hinweis.
// Actual:   kompiliert. Runtime: `KyoApp$FailureException: Uncaught error NotFound(42)`, "bestellt" wird nicht ausgegeben. Wie erwartet.
//           (scala-cli, Scala 3.10.1, ohne zusätzliche Compiler-Flags, 2026-12-23)
// E3-Test (2026-12-24): mit -Wall (alle Warnungen, u. a. -Wvalue-discard, -Wnonunit-statement, -Wunused:all) keine Warnung.

package pilot.kyo.ex3

import kyo.*

case class Order(id: Long, name: String)
case class NotFound(id: Long)

def findOrder(id: Long): Order < Abort[NotFound] =
  if id == 1 then Order(1, "Buch") else Abort.fail(NotFound(id))

object KyoEx3 extends KyoApp:
  run {
    findOrder(42).andThen(Console.printLine("bestellt"))
  }
