// Prüft, ob munit `compileErrors` Fehler sieht, die erst durch Compiler-Flags entstehen (Flag-Set E3).
// Ergebnis 2026-12-24 (munit 1.1.1 und 1.3.7, Scala 3.10.1): nein.
//   TYPE:    echter Typfehler wird gemeldet.
//   NONUNIT: leer, obwohl derselbe Code als normale Datei mit den Flags nicht kompiliert ("unused value of type cats.effect.IO[Unit]").
//   DISCARD: leer.
// Grund (Vermutung, nicht in der Doku geprüft): compileErrors prüft nur Typen; Warnungen und -Wconf greifen später.
// Ausführen: scala-cli test test/munit-compile-errors-check
//> using scala 3.10.1
//> using dep org.typelevel::cats-effect:3.7.1
//> using test.dep org.scalameta::munit:1.3.7
//> using options -Wvalue-discard -Wnonunit-statement -Wconf:msg=(unused.*value|discarded.*value|pure.*statement):error -language:strictEquality

import cats.effect.IO

class CheckSuite extends munit.FunSuite {
  test("type error is reported") {
    println("TYPE: [" + compileErrors("val x: Int = \"a\"") + "]")
  }
  test("nonunit statement (F1) reported?") {
    println("NONUNIT: [" + compileErrors("def f: IO[Unit] = { IO.println(\"a\"); IO.unit }") + "]")
  }
  test("value discard reported?") {
    println("DISCARD: [" + compileErrors("def g: Unit = IO.println(\"a\")") + "]")
  }
}
