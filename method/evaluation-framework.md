# Wertesystem (Evaluation Framework)

Stand: 2026-12-21 · **v0, Entwurf.** Wird im Pilotversuch erprobt und vor der Implementierung als v1 fixiert (commit + Git-Tag).
Erstellt mit Claude, Belege unten. `[offen]` = noch zu entscheiden, `[Pilot]` = im Pilotversuch prüfen.

Bisher enthalten: Code-Umfang (Sub-Frage 1) und Diff-Kennzahl (Sub-Frage 3).
Fehlt noch: Fehlerklassen-Taxonomie (Sub-Frage 2), Cognitive Dimensions.

Grundsatz: Jede Regel hat eine Begründung, und jede Regel ist vor dem Messen festgelegt.
Sonst kann man die Regeln nachträglich so wählen, dass ein gewünschtes Ergebnis herauskommt.

## 1. Code-Umfang

### 1.1 Messgröße

**Physische Codezeilen ohne Leer- und Kommentarzeilen**, gezählt mit `cloc` (Spalte `code`).

Begründung:
- Zählregeln für Codezeilen sind nur vergleichbar, wenn sie vorher explizit festgelegt werden, am besten als Checkliste
  (was zählt, was nicht). Das ist der Kern von Park (1992), der Standardreferenz zum Zählen von Quellzeilen. #zu-prüfen
- Physische Zeilen sind einfach und mit einem Werkzeug reproduzierbar. Logische Anweisungen bräuchten einen eigenen Zähler für Scala.
- Lux (2021, S. 52) nutzt dieselbe Größe für einen Sprachvergleich in einer Bachelorarbeit und begründet die Vergleichbarkeit damit,
  dass alle Varianten von derselben Person stammen.
- Die eigene Analyse des VirtusLab-Repos (Exposé) nutzt ebenfalls `cloc` 2.10. Die Zahlen sind damit vergleichbar.

Schwäche: Physische Zeilen hängen stark von der Formatierung ab. Deshalb wird vorher normalisiert (1.2).

### 1.2 Normalisierung mit scalafmt

Vor jeder Messung wird der gesamte Code mit **einer** festen Konfiguration formatiert. Sie liegt einmal im Root des Mess-Repos
und gilt für alle drei Varianten.

Vorschlag v0 (gegen die Doku von scalafmt 3.11.5 geprüft und an einem Beispiel getestet):

```hocon
version = 3.11.5
runner.dialect = scala3
maxColumn = 80
newlines.source = unfold
rewrite.rules = [Imports, RedundantBraces, RedundantParens, SortModifiers]
rewrite.imports.selectors = unfold
rewrite.imports.sort = ascii
rewrite.scala3.convertToNewSyntax = true
rewrite.scala3.optionalBraces.enabled = true
rewrite.scala3.optionalBraces.oldSyntaxToo = true
```

| Einstellung | Warum |
| --- | --- |
| `maxColumn = 80` | **Entschieden 2026-12-21.** Standardwert von scalafmt, also keine eigene Wahl. Die Doku begründet 80 damit, dass es auf einen geteilten Laptop-Bildschirm und in die mobile GitHub-Ansicht passt, und rät, vor einem Wert über 100 lieber den Code umzubauen. Die bisherigen Test-Configs nutzen 100 |
| `newlines.source = unfold` | Ignoriert die Zeilenumbrüche des Autors vollständig. Damit hängt die Zeilenzahl nicht mehr davon ab, wie man den Code getippt hat (Test unten) |
| `optionalBraces` + `convertToNewSyntax` | Alle Varianten in derselben Scala-3-Syntax (Einrückung statt `{}`, `if … then`). In `cloc` zählt eine Zeile mit nur `}` als Codezeile. Gemischte Stile würden die Zahl verfälschen |
| `Imports` mit `selectors = unfold` | Ein Import pro Zeile. Gruppierte Imports (`import a.{B, C}`) zählen sonst je nach Laune eine oder mehrere Zeilen |
| `RedundantBraces`, `RedundantParens`, `SortModifiers` | Entfernt stilistische Unterschiede ohne Bedeutung |

**Test (2026-12-21, `scala-cli fmt`, `cloc` 2.10):** dieselbe kleine Cats-Effect-Funktion einmal kompakt und einmal umbrochen getippt.

| `newlines.source` | kompakt getippt | umbrochen getippt |
| --- | --- | --- |
| Standard (classic), `maxColumn` 80 | 8 | 12 |
| `fold`, `maxColumn` 80 | 7 | 10 |
| `unfold`, `maxColumn` 80 | **14** | **14** |
| `unfold`, `maxColumn` 120 | 14 | |

**Entschieden 2026-12-21: zwei Messungen.**
- **Realistisch:** Code so lesbar geschrieben, wie man ihn in der Praxis schreiben würde, formatiert mit dem Standard (`newlines.source` nicht gesetzt).
  Weil der Standard die eigenen Umbrüche übernimmt, gelten dafür feste Schreibregeln, in allen Varianten gleich:
  ein Effekt (Generator `<-`) pro Zeile, `if`/`else`-Zweige auf eigenen Zeilen. Liste im Pilot vervollständigen `[Pilot]`.
- **Normalisiert:** derselbe Code mit `newlines.source = unfold`, unabhängig vom Tippstil.
- In der Arbeit werden beide berichtet. Stimmen die Rangfolgen überein, ist das Ergebnis robust gegen die Formatierung.

Nur `unfold` liefert unabhängig vom Autor dieselbe Zahl. Der Code wird dadurch sehr vertikal, aber gleichmäßig für alle Varianten.
Absolute Zahlen sind deshalb nur innerhalb dieser Arbeit vergleichbar. Das gilt für jede Formatierungsregel.

**Sensitivitätsprüfung `[Pilot]`:** zusätzlich mit `maxColumn = 120` messen. Bleibt die Rangfolge der Varianten gleich,
hängt das Ergebnis nicht an der Zeilenbreite. Das ist wichtig, weil Kyo-Signaturen (`A < (Sync & Abort[E])`) lang sind
und bei 80 Zeichen eher umbrechen.

### 1.3 Was zählt

| Teil | Zählt? | Begründung |
| --- | --- | --- |
| Code, der vom Effect-System abhängt: Services, DB-Zugriff, HTTP-Handler, Fehlertypen, `main`/Verdrahtung | ja | Genau dort unterscheiden sich die Varianten |
| Imports | ja, Anteil zusätzlich getrennt ausweisen (**entschieden 2026-12-21**, Anteil per `grep -c '^import'`) | Gehören zum Aufwand (CE braucht oft `cats.syntax.all.*` usw.), durch `selectors = unfold` normalisiert |
| Gemeinsames Modul ohne Effekte (Domänenmodell, SQL-Schema) | nein | In allen Varianten identisch, verwässert nur den Unterschied. Als sbt-Teilprojekt `shared` auslagern |
| Tests | nein (**entschieden 2026-12-21**) | Messen nicht das Effect-System, sondern die Testbibliothek. Tests dienen als Nachweis, dass alle Varianten dieselbe Fachlogik haben |
| `build.sbt` | nein, Abhängigkeiten als Liste getrennt berichten | Kein Anwendungscode, aber Teil des Aufwands |
| Leerzeilen, Kommentare | nein | `cloc` trennt sie automatisch |

### 1.4 Gleiche Konventionen für alle Varianten

- **Explizite Rückgabetypen** an allen öffentlichen Methoden. Sonst versteckt Typinferenz die unterschiedlich langen Effekt-Typen,
  und die Typen sind zugleich Teil der Typsicherheit.
- Gleiche Namen, gleiche Dateistruktur, gleiche Fachlogik (siehe `CLAUDE.md`).
- „Idiomatisch“ heißt: so, wie es die offizielle Doku und die Beispiele der jeweiligen Bibliothek zeigen. Nachweis per Belegpflicht, siehe Abschnitt 3.

### 1.5 Werkzeuge und Ablauf

1. Formatieren: `scalafmt` 3.11.5 mit der Config aus 1.2 (z. B. `sbt scalafmtAll` oder `scala-cli fmt`)
2. Zählen: `cloc` 2.10, `cloc --by-file --csv <variante>/src/main`
3. Versionen beider Werkzeuge im Methodik-Kapitel nennen

Idee `[offen]`: zusätzlich Zeichen ohne Leerraum oder Tokens zählen. Diese Größe ist unabhängig von Zeilenumbrüchen.

## 2. Kombinierbarkeit: Diff-Kennzahl

### 2.1 Messgröße

Pro Variante und Übergang Stufe n → n+1: **hinzugefügte, geänderte und gelöschte Codezeilen**, gemessen mit `cloc --diff`.

**Entschieden 2026-12-21:** hinzugefügt + geändert als Hauptzahl, gelöscht getrennt, dazu relativ zur Größe der Stufe n.

- **Hauptkennzahl: hinzugefügt + geändert.** Das entspricht „Churned LOC“ bei Nagappan & Ball (2005).
  Gelöschte Zeilen werden getrennt berichtet, wie dort. #zu-prüfen (Definition im PDF nachlesen)
- Geänderte Zeilen sind für diese Arbeit besonders wichtig: Muss Cats Effect in Stufe 3 bestehende Signaturen auf `EitherT` umstellen,
  zeigt sich das als geänderte Zeilen im alten Code, nicht als neue Zeilen.
- **Relativ:** zusätzlich (hinzugefügt + geändert) / Codezeilen der Stufe n. Damit sind Varianten unterschiedlicher Größe vergleichbar.

Warum `cloc --diff` und nicht nur `git diff --numstat`:
- `cloc --diff` ignoriert Leer- und Kommentarzeilen und weist geänderte Zeilen getrennt aus (lokal mit `cloc` 2.10 getestet).
- `git diff --numstat` zählt eine geänderte Zeile als eine gelöschte plus eine hinzugefügte und zählt Leerzeilen mit.
- Gegenprobe mit `git diff --numstat --diff-algorithm=histogram`. Nugroho et al. (2020) zeigen, dass verschiedene Diff-Algorithmen
  bei 1,7 % bis 8,2 % der Commits andere Churn-Werte liefern, und empfehlen ausdrücklich `histogram`.

### 2.2 Voraussetzungen

- Beide Stände vor dem Diff mit derselben Config formatieren. Sonst zählen Formatierungsänderungen mit.
- **Entschieden 2026-12-21: ein Ordner pro Stufe und Variante** (z. B. `kyo/stage1/` bis `kyo/stage5/`), einfacher zu verwalten.
  Stufe n+1 entsteht als Kopie von Stufe n und wird dann erweitert. Gemessen wird mit `cloc --diff kyo/stage2 kyo/stage3`.
  Wird ein Fehler in einer frühen Stufe korrigiert, die Korrektur in alle späteren Stufen übernehmen.
- Stufe n+1 baut auf Stufe n auf und fügt nur das neue Merkmal hinzu. Umbauten ohne Bezug zur neuen Stufe sind verboten.
  Sind sie doch nötig, werden sie dokumentiert und getrennt ausgewiesen.

### 2.3 Boilerplate direkt zählen

**Entschieden 2026-12-21: ja, als ergänzende Kennzahl.** Liste der Ausdrücke pro Bibliothek im Pilot aufstellen `[Pilot]`,
jeden Eintrag mit der offiziellen Doku begründen, vor der Implementierung fixieren. Gezählt per `grep`.

Für den Übergang 2 → 3 zusätzlich zählen, wie oft Code nur zum Umwandeln zwischen Effekt-Typen dient,
z. B. `EitherT.liftF`, `EitherT.rightT`, `.value`, `IO.pure` in CE. Das macht die Transformer-Schichten aus Sub-Frage 3 direkt sichtbar.
Die Liste der Ausdrücke muss vor der Implementierung feststehen.

## 3. Idiomatischer Code: Belegpflicht

**Entschieden 2026-12-22: Belegpflicht statt externem Review** (vorerst, mit Prof. Gärtner zu klären, siehe `orga/supervisor-questions.md`).

Abweichung vom Exposé (eingetragen in `method/expose-deviations.md`): Dort ist ein externer Review durch eine unabhängige, Scala-erfahrene Person vorgesehen.
Persönlich ist keine solche Person bekannt. Stattdessen wird jedes Muster belegt.

- **Regel:** Jedes bibliotheksspezifische Konstrukt (z. B. `parTupled`, `EitherT`, `Resource` in CE, `Async.zip`, `Abort`, `Scope` in Kyo,
  `Future.sequence`, `recoverWith` bei Futures) bekommt einen Beleg: offizielle Doku oder offizielle Beispiele der Bibliothek,
  in der gepinnten Version (Kyo auf Tag `v1.0.0-RC7`, CE 3.7.1).
- **Wann:** beim Implementieren, nicht nachträglich. Gesammelt in einer Belegtabelle (Konstrukt · Variante · Stufe · Beleg-Link),
  Datei wird im Pilot angelegt `[Pilot]`. Nicht als Kommentar im Code, damit die Zählung unberührt bleibt.
- **Ohne Beleg:** Findet sich für ein Konstrukt kein Beleg, wird es in der Tabelle markiert und im Abschnitt
  „Bedrohungen der Validität“ genannt.
- **Begründung:** „Idiomatisch“ wird so nachprüfbar. Jeder Leser kann jedes Muster gegen die Quelle prüfen,
  statt einem einzelnen Gutachter vertrauen zu müssen.
- **Grenze:** Belegt ist nur, dass ein Muster offiziell vorgesehen ist, nicht, dass es das beste ist.
  Die Doku zeigt nicht immer den kürzesten Weg. Im Validitätsabschnitt nennen.

## 4. Was noch zu bedenken ist

1. **Getypte Fehler (wichtigste offene Entscheidung):** Mit `Throwable` braucht CE kein `EitherT`, mit getypten Fehlern schon.
   Das verändert beide Kennzahlen stark. Vorschlag: CE in Stufe 2 und 3 zweimal messen. Mit dem Prof klären (`orga/supervisor-questions.md`).
2. **Bibliotheken für HTTP, JSON und DB** beeinflussen die Zeilenzahl womöglich stärker als das Effect-System. Wo möglich, dieselbe
   Bibliothek für alle drei Varianten, sonst Unterschiede getrennt ausweisen (vgl. die zwei DB-Messungen in Stufe 5 im Exposé).
3. **Reihenfolge-Effekt:** Die zuerst gebaute Variante ist meist umständlicher, weil man die Fachlogik dabei erst versteht.
   Gegenmaßnahme: Die Reihenfolge der Varianten pro Stufe wechseln und das im Validitätsabschnitt nennen (Wohlin et al. 2012, interne Validität).
4. **KI-generierter Code** hat einen anderen Stil. Die gemessenen Varianten sollten selbst geschrieben sein, sonst trägt die Begründung
   von Lux (eine Person, ein Stil) nicht mehr.
5. **Rangfolge statt absoluter Zahlen:** Wegen der Normalisierung sind nur die Verhältnisse zwischen den Varianten aussagekräftig.
   So auch in der Auswertung formulieren.
6. **Freiheitsgrade der Forschenden:** Config, Zählregeln und Boilerplate-Liste vor der Implementierung fixieren (Tag), danach nur mit
   dokumentierter Begründung ändern.

## Quellen

Prüfstand 2026-12-21. Bibliografische Daten über Crossref geprüft. Inhaltliche Aussagen mit `#zu-prüfen` vor dem Zitieren im PDF nachlesen.

- Park, R. E. (1992): *Software Size Measurement: A Framework for Counting Source Statements*. Technical Report CMU/SEI-92-TR-020,
  Software Engineering Institute, Carnegie Mellon University. DOI [10.21236/ADA258304](https://doi.org/10.21236/ADA258304)
- Nagappan, N.; Ball, T. (2005): Use of Relative Code Churn Measures to Predict System Defect Density.
  In: *Proc. 27th International Conference on Software Engineering (ICSE 2005)*, S. 284–292. DOI [10.1109/ICSE.2005.1553571](https://doi.org/10.1109/ICSE.2005.1553571)
- Nugroho, Y. S.; Hata, H.; Matsumoto, K. (2020): How different are different diff algorithms in Git? *Empirical Software Engineering* 25(1),
  S. 790–823. DOI [10.1007/s10664-019-09772-z](https://doi.org/10.1007/s10664-019-09772-z). Empfehlung `histogram` im Abstract nachgelesen
- scalafmt-Doku, Version 3.11.5: [Configuration](https://scalameta.org/scalafmt/docs/configuration.html)
  (Abschnitte `maxColumn`, `newlines.source`, `Imports`, `rewrite.scala3`), Quelltext der Doku auf Tag `v3.11.5` gelesen
- `cloc` 2.10: `cloc --help`, Option `--diff`, lokal getestet
- Lux (2021), S. 52; Wohlin et al. (2012); eigene `cloc`-Analyse des VirtusLab-Repos: siehe `src/expose/expose.bib`
