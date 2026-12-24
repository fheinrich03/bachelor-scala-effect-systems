# Typische Entwicklerfehler (Beleg für „typisch“, E1)

Stand: 2026-12-24 · Recherche mit Claude Code (drei Sub-Agenten: Future/Compiler, Cats Effect, Kyo), Stichproben von Claude nachgeprüft.
**Zum Ansehen für Felix:** Liste der Entwicklerfehler festlegen (Abschnitt „Vorschlag“), dann E1 in `method/evaluation-framework.md` entscheiden.

## Zweck

Die Taxonomie ordnet selbst eingebaute Entwicklerfehler in Fehlerklassen ein (E1, Variante C: Umgebungsfehler × Entwicklerfehler).

Begriffe: Ein **Umgebungsfehler** hat seine Ursache außerhalb des Programms (Client, Datenbank, Netzwerk) und tritt auch bei korrektem
Code auf (die fünf aus dem Exposé, E4). Ein **Entwicklerfehler** ist ein Fehler im Code selbst (F1–F12 unten).
Anders als bei Gao et al. (echte Bugs aus GitHub) sind die Fehler konstruiert. Damit die Aussage „typische Fehler“ trägt,
muss jeder Entwicklerfehler **von außen belegt** sein: Die Doku warnt davor, Nutzer berichten davon, oder Werkzeuge existieren dagegen.
Diese Notiz ist der Beleg und gehört später in Methodik und Validität.

## Vorgehen

- Gesucht in: offizieller Doku und Scaladoc (gepinnte Versionen: Kyo `v1.0.0-RC7`, Cats Effect 3.x), GitHub-Issues/PRs/Discussions
  (`typelevel/cats-effect`, `getkyo/kyo`, `scala/scala`, `scala/scala3`), Stack Overflow (über die Stack-Exchange-API, weil
  stackoverflow.com direkt nicht abrufbar war), Scala-Foren, Blogs von Maintainern.
- Belegstärke: **D** = offizielle Doku/Scaladoc (Maintainer warnen) · **I** = Issue/PR (Problem ist real aufgetreten) ·
  **S** = Stack Overflow/Forum (Nutzer bleiben hängen, Score als Hinweis) · **B** = Blog.
- ✓ = Zitat von Claude am 2026-12-24 direkt an der Quelle nachgeprüft. Ohne ✓: aus dem Bericht des Sub-Agenten, vor dem Zitieren prüfen.
- Wie der Fehler auffällt (Klasse), ist für die meisten Einträge **erwartet, nicht getestet**. Getestet sind nur die Pilot-Szenarien.

## Entwicklerfehler (bibliotheksübergreifend zusammengefasst)

### F1. Effekt verworfen (als Anweisung, nicht verkettet) · Stufe 1 · Pilot ex4

`save(); IO.println("fertig")`: `save()` wird nie Teil des Programms (CE, Kyo) bzw. läuft unbeobachtet (Future).

- **D** CE-FAQ ✓, https://typelevel.org/cats-effect/docs/faq: „Consequently this code will not print anything.“
- **D** CE Getting Started, https://typelevel.org/cats-effect/docs/getting-started: „It is recommended to enable warnings for non-unit statements“.
- **D** Kyo-README RC7 ✓, https://github.com/getkyo/kyo/blob/v1.0.0-RC7/README.md (Z. 50): „These Scala compiler flags are required when working with Kyo.
  They catch common mistakes (silently discarded effects, untyped equality) that the API surface relies on you not making“.
- **I** cats-effect #3646 ✓ (offen), https://github.com/typelevel/cats-effect/issues/3646: FAQ für die Warnung „unused value of type cats.effect.IO[Unit]“.
- **I** Compiler-Flags eingeführt ✓: scala/scala #9893 (`-Wnonunit-statement`, 2022-07-29), scala/scala3 #15975 (`-Wvalue-discard`, 2023-01-09, Scala 3.3.0),
  scala/scala3 #16936 (Port `-Wnonunit-statement`, 2023-02-21, Scala 3.3.1).
- **S** Pre-SIP „Limiting value discards“, https://contributors.scala-lang.org/t/pre-sip-limiting-value-discards/3729: „an actual common pitfall for scala novices.“
- **B** VirtusLab 2026-04 ✓ (Kyo), https://virtuslab.com/blog/scala/comparing-effect-systems-in-scala-kyo-gears-and-ox: „silent no-ops that can be a nasty surprise during refactors“.
- Werkzeuge dagegen: WartRemover `Discard.Future`, typelevel-scalafix `TypelevelUnusedIO` (nur Scala 2.13), Compiler-Plugin Zerowaste.
- **Belegstärke: sehr stark** (alle drei Bibliotheken, D + I).

### F2. Verschachtelter Effekt (`map` statt `flatMap`, `yield` eines Effekts) · Stufe 1

`for a <- x yield save(a)` ergibt `IO[IO[Unit]]`, der innere Effekt läuft nie.

- **B** Andrea Fiore, https://afiore.github.io/website/blog/2020/02/15/discarding-io: „This results in an expression of type IO[IO[Unit]], which … yet compiles just fine.“
- **B** Richard Dallaway (underscore.io), https://underscore.io/blog/posts/2016/11/24/value-discard.html: mit `Either`, Ergebnis `Right(())`, „signalling to us that all was well“; empfiehlt die Value-Discard-Warnung.
- **D** Kyo `kyo-kernel/README.md` RC7 (Z. 77): Verschachteln wird beim Kompilieren abgelehnt, „the fix is `.flatten`“.
- Erwartung: CE/Future still falsch, wenn das Ergebnis zu `Unit` wird (dann fängt `-Wvalue-discard` es); Kyo Compile-Time.
- **Belegstärke: mittel** (B in zwei Bibliotheken, D für Kyo).

### F3. Getypter Fehler nicht behandelt · Stufe 2 · Pilot ex1

- **D** Kyo-README RC7 ✓ (Z. 11): „an error path left unhandled does not compile“, **aber** `kyo-core/README.md` ✓ (Z. 99):
  „The `run` block accepts `A < (Async & Scope & Abort[Any])`“, am Programmrand also Runtime (`KyoApp.FailureException`).
- **D** Kyo `kyo-prelude/README.md` RC7 (Z. 86–87), Teilbehandlung einer Fehler-Union: „`Abort.run[E1]` peels off `E1` and leaves `Abort[E2]` in the remaining row.“
- **D** Cats-Doku zu `EitherT`, https://typelevel.org/cats/datatypes/eithert.html: „a large amount of boilerplate is required to handle errors“ (Beleg für den Aufwand, nicht für den Fehler selbst).
- **Belegstärke: mittel** (vor allem Kyo-Doku). Für CE/Future kein eigener Beleg gefunden, dass das Vergessen typisch ist.
- Für die Arbeit interessant: Die README-Aussage „does not compile“ gilt nur bis zum Programmrand (Pilot ex3 zeigt das).

### F4. Fehler als Exception statt im Typ (`throw` statt `Abort.fail`, Exception in `map`) · Stufe 2 · Pilot ex2

- **D** Kyo `Sync.scala` RC7 (Z. 22): Sync enthält `Abort[Nothing]` „to represent potential panics (untracked, unexpected exceptions)“;
  `kyo-prelude/README.md` (Z. 32): `recover` „leaves it unhandled in `Abort[Nothing]`“; `kyo-direct/README.md` (Z. 187): „a `throw` from a bound value would bypass the `Abort` row entirely“.
- **D** Kyo `Async.scala` RC7 ✓ (Z. 797), Interop: „Failed futures result in a panic.“
- **S** Stack Overflow 54677385 (Score 8), https://stackoverflow.com/questions/54677385: „don't write code like `IO(blah).map(a => mightThrow(a))`“.
- **D** CE `IO.scala`, Scaladoc zu `pure`: „This should ''only'' be used if the value in question has "already" been computed!“ (Seiteneffekt in `IO.pure`).
- **D** Future-Doku, https://docs.scala-lang.org/overviews/core/futures.html: Fatale Exceptions → „the `Future` … will never complete.“
- **Belegstärke: stark** (D in allen drei Bibliotheken).

### F5. Fehlerwert ignoriert (`Either` im Effekt verworfen) · Stufe 2 · Pilot ex3

- **Kein direkter Beleg gefunden** (CE-FAQ und Blogs behandeln verworfene `IO`, nicht verworfene `Either`).
- Indirekt: underscore.io-Post zu F2 (verworfenes `Either` führt zu `Right(())`). Kyo: `Maybe` statt `Abort` wird als normaler Wert
  durchgereicht, statt abzubrechen, https://users.scala-lang.org/t/exploring-kyo-idiomatic-usage/12192 (Kyo 1.0 RC1).
- **Belegstärke: schwach.** Entweder nur als aus dem Pilot abgeleitet kennzeichnen oder weiter suchen.

### F6. Falscher oder zu breiter Handler · Stufe 2

- **D** Kyo `kyo-prelude/README.md` RC7 (Z. 65): `recover` mit einem Handler lässt Panics durch, mit zweitem Handler oder `run` werden sie geschluckt.
- **D** Kyo `kyo-core/README.md` RC7 (Z. 909–911, 927): Interrupt endet als `Result.Panic`; ein Catch-all auf `Result` schluckt ihn (Schlussfolgerung des Sub-Agenten).
- **B** Gist von Daniel Spiewak (CE-Maintainer), https://gist.github.com/djspiewak/ac72649347dc2ce3c384f996d3ea7a58: Bei `EitherT[IO, …]` greift
  `attempt`/`handleErrorWith` nur den `Left`-Kanal, die IO-Exception entkommt. Spiewak: „absolutely fascinating and concerning.“
- **Belegstärke: mittel.**

### F7. Fehler in nebenläufiger Arbeit nicht beobachtet (Fiber, Fire-and-forget) · Stufe 3

- **D** CE-Tutorial, https://typelevel.org/cats-effect/docs/tutorial: „if there is an error in a fiber the `join` call to that fiber will _not_ raise it“.
- **D** CE `IO.scala`, Scaladoc zu `start`: „creates a potential memory leak“; Discussion #3190 (Fire-and-forget „not a good default“).
- **S** Stack Overflow 76590674: `PSQLException` in einem gestarteten Fiber, „the application won't fail, but stay on“.
- **D** Kyo `kyo-core/README.md` RC7 ✓ (Z. 231): „A leaked unscoped fiber is a resource leak in practice.“
- **D** Future-Doku: `foreach` „is only called if the future is completed successfully“; **S** Stack Overflow 61630476: „exceptions get silently dropped by default“.
- **Belegstärke: stark** (alle drei Bibliotheken).

### F8. Ungewollt sequentiell statt parallel · Stufe 3

- **D** Scala 3 Book, https://docs.scala-lang.org/scala3/book/concurrency.html: Schritte im `for` „would be executed sequentially, not in parallel“.
- **S** Stack Overflow 19045936 (Score 83): „The following will always run sequentially …“
- **D** Kyo `kyo-core/README.md` RC7 ✓ (Z. 109): „`Kyo.*` is sequential, `Async.*` is parallel.“
- **Achtung:** Das Ergebnis bleibt richtig, nur die Laufzeit ändert sich. Passt nicht in die Fehlerklassen (die messen Korrektheit). Vorschlag: nicht aufnehmen.

### F9. Blockierender Aufruf im falschen Thread-Pool · Stufe 3/4

- **D** CE Thread-Modell ✓, https://typelevel.org/cats-effect/docs/thread-model: „running blocking code on our compute pool is very bad.“
- **D** Future-Doku: „there is a risk that the thread pool in the global execution context is starved“; **S** Stack Overflow 34641861 (Score 38).
- **I** Kyo #1431 (RC1): Blockierender Aufruf in `Sync.defer` wird nicht unterbrochen, laut Maintainer „an intentional design choice“.
- **Achtung:** wie F8 vor allem ein Leistungsproblem. Vorschlag: nicht aufnehmen, höchstens bei Timeout (F10) erwähnen.

### F10. Timeout greift nicht · Stufe 4

- **D** CE-FAQ ✓: „effects constructed with `delay` or `blocking` are _uncancelable_“; Scaladoc zu `timeout`: „If the source effect is uncancelable, a `TimeoutException` will never be raised.“
- **I** cats-effect #3077 ✓: „`IO.readLine.timeoutTo(...)` not cancelling the `readLine` after timeout.“
- **D** Kyo `kyo-core/README.md` RC7 ✓ (Z. 133): „`Async.race` completes only on a successful computation … it waits indefinitely for a success.“ (Z. 61): unendliche Dauer schaltet `Async.timeout` ab.
- **S** Future: keine Cancellation (Stack Overflow 16009837, Score 58). Laut `CLAUDE.md` wird fehlende Cancellation bei Future nicht bewertet.
- **Belegstärke: stark** (CE, Kyo).

### F11. Ressource zu früh, doppelt oder gar nicht freigegeben · Stufe 5

- **D** CE Resource-Doku, https://typelevel.org/cats-effect/docs/std/resource: „finalization happens as soon as the `use` block finishes“;
  `Resource.scala`, Scaladoc zu `allocated`: „potentially unsafe api which can cause a resource leak if not used correctly“.
- **D** Kyo `kyo-core/README.md` RC7 ✓ (Z. 339): „Only the returned value is covered … Split it into two `acquireRelease` calls“;
  `kyo-sql/README.md` RC7 (Z. 281–284): „the result is wrong rows rather than an error“ (`SET search_path` über einen Pool).
- **S** Future: Stack Overflow 20720708: „close() would be called before the futures inside the block had completed“.
- **Belegstärke: stark** (alle drei Bibliotheken).

### F12. Bibliotheksspezifisch, kein gemeinsamer Operator

- Future startet sofort (eager) und ist nicht referenziell transparent: Scala 3 Book ✓ „A future starts running as soon as you construct it.“, Stack Overflow 25056957, 74082146.
- CE: bereits gestarteter Future in `IO.fromFuture(IO.pure(f))` (Scaladoc `fromFuture`). CE: `EitherT` zusammen mit Nebenläufigkeit/fs2 „generally not advisable“
  (Typelevel-Blog 2025-09-02, https://typelevel.org/blog/2025/09/02/custom-error-types.html), wichtig für E6.
- Kyo: `run`-Block vergessen, Handler-Reihenfolge ändert das Ergebnis.

### Ohne externe Quelle (bisher nur eigene Überlegung)

- **Neuer Fehler kommt später hinzu** (Funktion kann in Stufe n+1 zusätzlich scheitern). Nicht gezielt gesucht.
- `Ref`: `get` und danach `set` statt `update` (Race). Gesucht, nichts gefunden.

## Abgleich mit dem Pilot

| Pilot | Entwicklerfehler | Belegstärke |
| --- | --- | --- |
| ex1 Behandlung vergessen | F3 | mittel (vor allem Kyo-Doku) |
| ex2 nur als Exception | F4 | stark |
| ex3 Ergebnis ignoriert | F5 | **schwach**, kein direkter Beleg |
| ex4 Effekt nicht verkettet | F1 | sehr stark |

## Feste Liste: Vorschlag Claude, **akzeptiert von Felix am 2026-12-24**

Bedingung (Felix): Jeder Entwicklerfehler muss in den gepinnten Versionen auftreten können (Scala 3.10.1, CE 3.7.1, Kyo 1.0.0-RC7). Prüfung: Abschnitt „Aktualität“.

Kriterien: (a) in mindestens zwei Bibliotheken belegt, (b) mindestens ein Beleg aus offizieller Doku oder einem Issue,
(c) führt zu Absturz oder falschem Ergebnis (in Klassen einordnbar), (d) in die Beispielanwendung einbaubar.

- **Aufnehmen:** F1, F3, F4, F6, F7, F10, F11 (je Stufe die passenden). F2 aufnehmen, weil eng an F1 und in Kyo anders kodiert.
- **Unter Vorbehalt:** F5 (aus dem Pilot, Beleg schwach). Als „aus dem Pilot abgeleitet“ kennzeichnen.
- **Nicht aufnehmen:** F8, F9 (Leistung, kein falsches Ergebnis), F12 (nur eine Bibliothek).
- Nicht jeder Entwicklerfehler passt zu jedem Umgebungsfehler (z. B. F10 nur zu Timeout). Die Matrix wird deshalb dünn besetzt sein.

## Aktualität: Prüfung in den gepinnten Versionen (2026-12-24)

Pro Entwicklerfehler und Bibliothek ein Programm in `test/error-kinds-check/{future,cats-effect,kyo}/fN_*.scala`, geschrieben von drei Sub-Agenten,
ausgeführt auf Scala 3.10.1, CE 3.7.1, Kyo 1.0.0-RC7. Ergebnisse stehen im Kopf jeder Datei. Von Claude nachgeprüft: CE F2, F10; Future F3; Kyo F7
und die Flags aller Kyo-Dateien.

Klasse ohne Flags → mit dem festgelegten Flag-Set (E3, Kyo-README-Set), falls verschieden:

| Entwicklerfehler | Future | Cats Effect | Kyo | tritt auf? |
| --- | --- | --- | --- | --- |
| F1 Effekt verworfen | still falsch → Compile-Time | still falsch → Compile-Time | still falsch → Compile-Time | ja, überall |
| F2 verschachtelter Effekt | still falsch (mit Rückgabetyp-Annotation → Compile-Time) | still falsch, auch mit Flags (`>>`) | `map` = `flatMap`, also kein Fehler; konkrete Verschachtelung Compile-Time; generische Hilfsfunktion + `andThen` still falsch | ja / ja / teilweise |
| F3 getypter Fehler nicht behandelt | Runtime mit Typ-Hinweis (`MatchError`, Compiler warnt schon ohne Flags: „match may not be exhaustive“) | **nicht möglich:** Compile-Time | in Funktion Compile-Time, am Programmrand Runtime mit Typ-Hinweis | ja / nein / ja (Rand) |
| F4 Exception statt getyptem Fehler | Runtime ohne Hinweis | Runtime ohne Hinweis | Runtime ohne Hinweis (nur wenn die Exception nicht zum Fehlertyp `E` passt) | ja, überall |
| F5 Fehlerwert ignoriert | still falsch | still falsch | still falsch | ja, überall |
| F6 falscher/zu breiter Handler | still falsch (`recover { case _ => … }`) | Runtime ohne Hinweis (`EitherT`-Handler fängt IO-Exception nicht) | still falsch (Catch-all, auch Interrupt) / Runtime ohne Hinweis (`recover` mit einem Handler) | ja, überall |
| F7 Fiber-Fehler nicht beobachtet | still falsch | still falsch | still falsch (Kyo meldet gescheiterte Fibers gar nicht) | ja, überall |
| F10 Timeout greift nicht | Timeout greift, Arbeit läuft weiter (nicht bewertet) | still falsch (Ergebnis nach 2 s, keine `TimeoutException`) | still falsch (Ergebnis zu spät) | ja |
| F11 Ressource falsch freigegeben | Runtime ohne Hinweis | Runtime ohne Hinweis (hängt von der Ressource ab) | Leck (still falsch) / Runtime ohne Hinweis | ja, überall |

**Ergebnis:** Alle Entwicklerfehler der festen Liste können in den aktuellen Versionen auftreten. Ausnahmen sind selbst Ergebnisse:
F3 lässt sich in CE nicht still einbauen (der Compiler verlangt die Behandlung), F2 entsteht in Kyo nur in einer bestimmten Form.

Weitere Befunde:

- **Die Flags fangen fast nur F1.** F2 (außer Future mit Annotation), F5, F6, F7, F10 und F11 bleiben auch mit Flags unentdeckt, weil `>>`, `andThen`
  und `_ <-` das Verwerfen ausdrücklich erlauben.
- **F3 bei Future:** Die Warnung „match may not be exhaustive“ gehört nicht zum Kyo-README-Set, bleibt also eine Warnung (E2.2: zählt nicht als Compile-Time).
- **Flag-Matrix** (`test/flag-matrix.sh`, Ergebnis `test/flag-matrix-result.tsv`): 40 Dateien × 6 Einstellungen. Nur 7 Dateien ändern sich:
  F1/ex4 in allen Bibliotheken durch `-Wnonunit-statement`, Future F2 durch `-Wvalue-discard`. `-language:strictEquality` ändert nichts.
- **Offen: Einbauregel je Entwicklerfehler.** Die Sub-Agenten haben F2 unterschiedlich eingebaut (Future mit Rückgabetyp, CE mit `>>`, Kyo über eine generische
  Hilfsfunktion). Das Ergebnis hing davon ab. Vor der Messung muss pro Entwicklerfehler feststehen, wie er in jeder Variante eingebaut wird, sonst misst
  man den Schreibstil statt der Bibliothek.
- **Korrektur:** Der Kyo-Sub-Agent meldete, `-Wall -Werror` breche fast jedes Kyo-Programm wegen „@nowarn annotation does not suppress any warnings“ ab.
  Nachgeprüft: falsch, der Hinweis kommt von scala-cli und bricht nicht ab („Compiled project“). In den Dateiköpfen korrigiert. Achtung: Der Exit-Code
  von `scala-cli compile` war in diesen Läufen auch bei Compile-Fehlern 0, Ergebnis deshalb an der Ausgabe ablesen.

## Nebenbefund: Compiler-Flags (E3)

- Kyo nennt `-Wvalue-discard`, `-Wnonunit-statement` und `-Wconf:msg=(unused.*value|discarded.*value|pure.*statement):error` **„required“** ✓ (README Z. 50–55),
  dazu `-language:strictEquality`.
- CE empfiehlt die Non-Unit-Warnung (Getting Started). sbt-tpolecat setzt sie standardmäßig und fügt `-Werror` hinzu (`tpolecat_sbt` in `thesis/candidates.bib`).
- Folge: Strenge Warnungen als Fehler sind für **beide** Bibliotheken der dokumentierte Normalfall. Offen: `-language:strictEquality` für alle Varianten übernehmen? Kann Code kosten (`CanEqual`).

## Bibliotheksfehler in Kyo RC7 (keine Operatoren, aber Validität)

Laut Bericht des Sub-Agenten, nicht einzeln nachgeprüft:

- #2234 (RC7, offen): `KyoApp` wartet bei SIGINT nicht auf asynchrone Finalizer.
- #1991 (offen): Scope-Freigabe nach dem nächsten Effekt bei abnormalem Ende, in `ScopeTest` als `pendingUntilFixed`.
- #1990 (offen): `Async.gather` endet nie, wenn eine Eingabe eine Panic auslöst, in `AsyncTest` als `pendingUntilFixed`.

## Lücken der Recherche

- Kyo: keine Stack-Overflow- oder Reddit-Treffer, kaum Issues zu Fehlbedienung. Die Belege kommen fast nur aus der Doku (Kyo ist jung).
- CE: keine Seite „common pitfalls“, wenige Stack-Overflow-Fragen mit hohem Score zu überraschendem Verhalten.
- Kein Beleg für F5 und „neuer Fehler kommt hinzu“.
- Nicht abrufbar: tpolecat-Blogpost zu scalac-Flags (404), ein Blogpost auf levelup.gitconnected (403).
