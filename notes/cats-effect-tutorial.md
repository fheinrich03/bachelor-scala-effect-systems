## Basics

`object HelloWorld extends IOApp.Simple {`
- Ersetzt `def main`. Stattdessen wird `def run: IO[Unit]` implementiert, die Runtime führt dieses `IO` aus.

`a <- b` (in einer `for`-Comprehension)
- Definiert keinen Effekt, sondern führt Effekte nacheinander aus: Kurzschreibweise für `b.flatMap(a => ...)`
- `b` ist der Effekt, z. B. `IO[Int]`
- `a` ist der Name für das **Ergebnis** des Effekts, also ein `Int` und kein `IO[Int]`
- Für normale Werte ohne Effekt: `a = ...`

`IO.ref(0)`
- Effekt, der eine `Ref[IO, Int]` erstellt: veränderliche Variable, auf die mehrere Fibers sicher gleichzeitig zugreifen können
- `ref.get` liest den Wert, ist aber selbst wieder ein Effekt (`IO[Int]`). `.get` gibt es nur auf `Ref`, nicht auf `IO`
- Schreiben: `ref.set(x)`, `ref.update(f)`

`IO.sleep(duration)`
- Pausiert nur die Fiber. Der Thread bleibt frei (anders als `Thread.sleep`)
