//> using scala 3.10.1
//> using dep org.typelevel::cats-effect:3.7.1

// Szenario 2: Fehler nur als Exception im IO, nicht im Typ.
// Frage: Was passiert mit einem Fehler, den der Typ nicht kennt? (Gegenprobe, Grenze des Typsystems)
//
// Erwartet: kompiliert. Zur Runtime bricht das Programm mit NoSuchElementException ab.
//           Der Typ IO[Order] sagt nichts über den konkreten Fehler (nur das allgemeine Throwable,
//           das in jedem IO steckt). Klasse: Runtime ohne Hinweis (falls E2 so entschieden wird).
// Actual:   kompiliert. Runtime: `java.util.NoSuchElementException: Order 42`, Programmabbruch. Wie erwartet.
//           (scala-cli, Scala 3.10.1, ohne zusätzliche Compiler-Flags, 2026-12-23)

package pilot.catseffect.ex2

import cats.effect.{IO, IOApp}

case class Order(id: Long, name: String)

def findOrder(id: Long): IO[Order] =
  if id == 1 then IO.pure(Order(1, "Buch"))
  else IO.raiseError(new NoSuchElementException(s"Order $id"))

def describe(id: Long): IO[String] =
  findOrder(id).map(_.name)

object CeEx2 extends IOApp.Simple:
  def run: IO[Unit] = describe(42).flatMap(IO.println)
