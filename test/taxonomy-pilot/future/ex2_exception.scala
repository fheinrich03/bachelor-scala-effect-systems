//> using scala 3.10.1

// Szenario 2: Fehler nur als Exception im Future, nicht im Typ.
// Frage: Was passiert mit einem Fehler, den der Typ nicht kennt? (Gegenprobe, Grenze des Typsystems)
//
// Erwartet: kompiliert. Zur Runtime bricht das Programm mit NoSuchElementException ab
//           (Await.result wirft die Exception des fehlgeschlagenen Future weiter).
//           Der Typ Future[Order] sagt nichts über den Fehler. Klasse: Runtime ohne Hinweis.
// Actual:   kompiliert. Runtime: `java.util.NoSuchElementException: Order 42`, Programmabbruch. Wie erwartet.
//           (scala-cli, Scala 3.10.1, ohne zusätzliche Compiler-Flags, 2026-12-24)

package pilot.future.ex2

import scala.concurrent.{Await, Future}
import scala.concurrent.ExecutionContext.Implicits.global
import scala.concurrent.duration.Duration

case class Order(id: Long, name: String)

def findOrder(id: Long): Future[Order] =
  if id == 1 then Future.successful(Order(1, "Buch"))
  else Future.failed(new NoSuchElementException(s"Order $id"))

def describe(id: Long): Future[String] =
  findOrder(id).map(_.name)

@main def futureEx2(): Unit =
  println(Await.result(describe(42), Duration.Inf))
