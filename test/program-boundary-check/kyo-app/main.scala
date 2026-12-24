// Programmrand-Test (2026-12-24, Claude). Ausführen: scala-cli run test/program-boundary-check/kyo-app
// Ergebnis: kompiliert; zur Runtime: kyo.KyoApp$FailureException: Uncaught error NotFound(42) (Runtime mit Typ-Hinweis)
// Vergleich: Kyo-README (v1.0.0-RC7, Z. 11) „an error path left unhandled does not compile“;
// kyo-core/README.md (RC7): „The run block accepts A < (Async & Scope & Abort[Any])“.
//> using scala 3.10.1
//> using dep io.getkyo::kyo-core:1.0.0-RC7
package kyoapp

import kyo.*

case class NotFound(id: Int)
def findOrder(id: Int): String < Abort[NotFound] = Abort.fail(NotFound(id))

object Main extends KyoApp:
  run {
    findOrder(42).map(o => Console.printLine(s"Bestellung: $o"))
  }
