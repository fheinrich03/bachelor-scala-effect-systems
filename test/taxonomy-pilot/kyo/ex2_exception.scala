//> using scala 3.10.1
//> using dep io.getkyo::kyo-core:1.0.0-RC7

// Szenario 2: Fehler nur als Exception, nicht im Typ.
// Frage: Was passiert mit einem Fehler, den der Typ nicht kennt? (Gegenprobe, Grenze des Typsystems)
//
// Erwartet: kompiliert. Zur Runtime bricht das Programm mit NoSuchElementException ab.
//           Der Typ `Order < Sync` sagt nichts über den Fehler. Klasse: Runtime ohne Hinweis.
// Actual:   kompiliert. Runtime: `Panic(java.util.NoSuchElementException: Order 42)`, Programmabbruch. Wie erwartet.
//           (scala-cli, Scala 3.10.1, ohne zusätzliche Compiler-Flags, 2026-12-23)

package pilot.kyo.ex2

import kyo.*

case class Order(id: Long, name: String)

def findOrder(id: Long): Order < Sync =
  Sync.defer {
    if id == 1 then Order(1, "Buch") else throw new NoSuchElementException(s"Order $id")
  }

def describe(id: Long): String < Sync =
  findOrder(id).map(_.name)

object KyoEx2 extends KyoApp:
  run(describe(42))
