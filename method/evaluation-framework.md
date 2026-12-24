# Wertesystem (Evaluation Framework)

Stand: 2026-12-21 · **v0, Entwurf.** Wird im Pilotversuch erprobt und vor der Implementierung als v1 fixiert (commit + Git-Tag).
Erstellt mit Claude, Belege unten. `[offen]` = noch zu entscheiden, `[Pilot]` = im Pilotversuch prüfen.

Bisher enthalten: Code-Umfang (Sub-Frage 1) und Diff-Kennzahl (Sub-Frage 3).
Fehlerklassen-Taxonomie (Sub-Frage 2): Gerüst mit offenen Entscheidungen E1–E6 und Ergebnissen des Pilots in Abschnitt 4.
Fehlt noch: Cognitive Dimensions.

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
| `CanEqual` (`derives CanEqual`, `given CanEqual`) wegen `-language:strictEquality` (E3) | ja, Anteil getrennt ausweisen (**entschieden 2026-12-24**) | Domänentypen im Modul `shared` zählen ohnehin nicht. Getrennt ausweisen zeigt, ob variantenspezifische Typen (z. B. eigene Fehlertypen für `EitherT`) zusätzlichen Aufwand erzeugen |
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

## 4. Typsicherheit: Fehlerklassen-Taxonomie

**Stand 2026-12-24: E1, E2, E3 und E6 entschieden, Einbauregel, E4 und E5 `[offen]`. Pilot mit allen drei Bibliotheken (unten).** Beantwortet Sub-Frage 2. Entscheidungen der Reihe nach treffen, eine nach der anderen.
Begriffe nach Cardelli (`thesis/02-fundamentals.typ`, `thesis/glossary.typ`).

### Ziel der Taxonomie

Für eine feste Liste typischer Fehler, in allen Varianten gleich umgesetzt, wird geprüft, **wann und wie** der Fehler auffällt.
Ein gutes Ergebnis heißt: Möglichst viele Fehler landen in einer frühen bzw. sichtbaren Klasse.
„Typsicherer“ bedeutet in der Arbeit konkret: Mehr Fehler fallen früher oder sichtbarer auf.
In der Arbeit: `thesis/04-methodology.typ`, Abschnitt „Fehlerklassen-Taxonomie“.

Drei Klassen aus dem Exposé:

- **Compile-Time:** Der Fehler fällt beim Kompilieren auf.
- **Runtime mit Typ-Hinweis:** Der Fehler tritt erst zur Runtime auf, der Typ kündigt ihn aber an.
- **Runtime ohne Hinweis:** Der Fehler tritt zur Runtime auf, der Typ sagt nichts darüber.

Vierte Klasse, **vorläufig** seit Pilot (2026-12-24), Abweichung vom Exposé (`method/expose-deviations.md` Abschnitt 2):

- **Still falsch:** kein Absturz, falsches Ergebnis. Der Fehler wird verworfen, das Programm läuft weiter, als wäre nichts passiert.
  Liegt außerhalb von Cardellis Schema: Das Programm verhält sich wie definiert, es ist kein Execution Error.

Reihenfolge von gut nach schlecht: Compile-Time → Runtime mit Typ-Hinweis → Runtime ohne Hinweis → still falsch.

Begriffe (2026-12-24): Ein Testfall verbindet einen **Umgebungsfehler** (Ursache außerhalb des Programms: Client, Datenbank, Netzwerk;
tritt auch bei korrektem Code auf) mit einem **Entwicklerfehler** (Fehler im Code selbst, F1–F12 in `notes/typical-error-kinds.md`).

Umgebungsfehler aus dem Exposé: Verbindungsabbruch, Serialisierungsfehler, nicht gefundene Ressource, Nebenläufigkeitskonflikt, Timeout.

### Pilot (2026-12-23/24)

Code: `test/taxonomy-pilot/` (Future, Cats Effect, Kyo; Future seit 2026-12-24, gleiche Kodierung wie CE: `Future[Either]`).
Ziel: nicht messen, sondern prüfen, ob die Klassen und das Vorgehen tragen. Läufe ohne zusätzliche Compiler-Flags, Gegenprobe mit `-Wall` (E3).

| Szenario | Frage | Future | Cats Effect | Kyo |
| --- | --- | --- | --- | --- |
| ex1: Fehler im Typ, Behandlung vergessen | Zwingt der Typ zur Behandlung? | Compile-Time (`Future[Either]`) | Compile-Time (`IO[Either]`) | Compile-Time (`Abort`) |
| ex2: Fehler nur als Exception | Was passiert mit Fehlern, die der Typ nicht kennt? | Runtime ohne Hinweis | Runtime ohne Hinweis | Runtime ohne Hinweis |
| ex3: Fehler im Typ, Ergebnis ignoriert | Kann der Fehler unbemerkt verloren gehen? | still falsch („bestellt“) | still falsch (`IO[Either]`, „bestellt“) | Runtime mit Typ-Hinweis (Absturz `NotFound(42)`) |
| ex3b: wie ex3 mit `EitherT` | Kürzt `EitherT` ab wie `Abort`? | – | „bestellt“ erscheint nicht, Fehler am Programmrand mit `foldF` behandelt (Fehlermeldung). Ohne Behandlung: Compile-Time wie ex1 (E2.3) | – |
| ex4: Effekt als Anweisung, nicht verkettet | Fällt auf, wenn ein Effekt nie Teil des Programms wird? | läuft unkontrolliert nebenher (Reihenfolge wechselt), Klasse offen | still falsch (`save()` läuft nie) | still falsch (`save()` läuft nie) |

Mit `-Wall`: ex3 in keiner Bibliothek eine Warnung. ex4 in allen drei Bibliotheken Warnung `unused value of type …` (E3).

Erkenntnisse:

1. **Die drei Klassen reichen nicht:** neue Klasse „still falsch“ (siehe oben).
2. **Das Ergebnis hängt von der Kodierung ab**, nicht nur von der Bibliothek: ex3 vergleicht eigentlich `Abort` mit `Either` im `IO`.
   Bei Kyo ist der Fehler Teil des Ablaufs (Effekt), bei `Either` im `IO` nur ein Wert, und Werte kann man versehentlich wegwerfen.
   Mit `EitherT` kürzt CE in ex3b ab wie Kyo. → betrifft E1 und E6.
3. **Fehler, die nicht im Typ stehen (ex2), unterscheiden die Bibliotheken nicht.** Future verhält sich in ex1 bis ex3 wie CE mit `IO[Either]`.
4. **Typsicherheit, Code-Umfang und Spielraum für Fehler des Entwicklers hängen zusammen:** Dieselbe Typsicherheit wie Kyo erreicht CE
   (zumindest in ex3) mit `EitherT`, also mit mehr Code. Die Taxonomie allein entscheidet den Vergleich daher nicht; sie zeigt,
   ob die Typsicherheit gleich ist, die Kosten dafür messen Code-Umfang und Diff-Kennzahl.
   Hypothese (Felix): Kyo bietet mehr Typsicherheit und weniger Raum für Fehler des Entwicklers bei weniger Code.
   Der Pilot zeigt nur, dass die Kriterien nicht unabhängig sind und eine Methode nötig ist, sie gemeinsam zu vergleichen.
5. **Compiler-Flags verschieben die Klasse in manchen Szenarien** (ex4: still falsch ohne Flag, Warnung mit `-Wall`), in anderen nicht (ex3). → E3.

Nicht im Pilot (Kandidaten für E1/E4, noch ungeprüft):

- **Fehler falsch behandelt:** z. B. ein Handler fängt mehr als gemeint (Kyo `Abort.run` fängt auch Panics, `recover` nicht) oder ein Fallback-Wert versteckt den Fehler.
- **Neuer Fehler kommt hinzu:** Eine Funktion kann später zusätzlich scheitern. Bricht der Aufrufer beim Kompilieren? Verbindet Typsicherheit mit Kombinierbarkeit (Diff-Kennzahl).
- **Fehler in parallelen Zweigen (Stufe 3):** Ein Zweig scheitert. Wird der andere abgebrochen, geht ein Fehler verloren?
- **Timeout (Stufe 4):** Steht der Timeout als Fehler im Typ oder nur als Exception? Hängt das Programm ohne Timeout?
- **Ressource nicht freigegeben (Stufe 5):** Ergebnis richtig, aber Verbindung bleibt offen.

Mögliche weitere Klassen, falls diese Szenarien aufgenommen werden: **hängt** (kein Absturz, kein Ergebnis) und **Leck**
(Ergebnis richtig, Nebenwirkung falsch). Erst aufnehmen, wenn ein Szenario sie wirklich braucht.

### E1. Was wird klassifiziert? **Entschieden 2026-12-24 (Felix): Variante C, Umgebungsfehler × Entwicklerfehler**

Die wichtigste Entscheidung.

- **A:** Jeder Umgebungsfehler, also die 5 Kategorien aus dem Exposé. Frage: Wo wird er in jeder Variante sichtbar?
- **B:** Fehler des Entwicklers wie bei Gao et al. (2017). Gezielt eine Lücke einbauen, z. B. „Behandlung von nicht gefunden vergessen“,
  und schauen, wann sie auffällt.
- **Vorschlag Claude:** Mischung. Für jeden Umgebungsfehler ein festes Szenario „Behandlung vergessen“, in allen Varianten gleich.
  Das macht die Zuordnung reproduzierbar.
- Lesen: Methodik-Teil von Gao et al. (`gao_bird_barr_2017` in `thesis/candidates.bib`).
- **Entschieden 2026-12-24:** Variante C. Die Fehler werden selbst eingebaut (Gao: echte Bugs aus GitHub). Damit „typisch“ belegt ist,
  kommen die Entwicklerfehler aus einer Recherche in Doku, Issues und Stack Overflow: `notes/typical-error-kinds.md` (F1–F12, Belegstärke, Vorschlag).
  Vergleich: Future als Nullpunkt (wie untypisiertes JavaScript bei Gao), Wert = wie viele typische Fehler CE und Kyo früher/sichtbarer machen
  und was das an Code kostet. **Validität:** konstruierte statt echter Bugs nennen (Aussage „x von y typischen Entwicklerfehlern“, nicht „x % der Bugs“).
- **Aus dem Pilot:** Das Ergebnis hängt fast vollständig davon ab, welches Muster pro Bibliothek festgelegt wird
  (idiomatisch, gleiche Kodierung oder gemischt). Mit `Either` im `IO` ist CE in ex3 still falsch, mit `EitherT` nicht.
  Die Wahl des Musters muss deshalb vor dem Messen feststehen und belegt sein (Abschnitt 3).

### E2. Genaue Grenzen der drei Klassen `[offen]`

- Zählt das allgemeine `Throwable`, das in jedem `IO` und `Future` steckt, als Typ-Hinweis?
  **Entschieden 2026-12-24 (Felix): nein.** Es steht überall und sagt deshalb nichts über den konkreten Fehler.
- Zählt eine Compiler-Warnung als Compile-Time oder nur ein Abbruch des Kompilierens?
  **Entschieden 2026-12-24 (Felix, Vorschlag Claude):** Compile-Time zählt nur, wenn das Kompilieren mit den festgelegten Flags (E3) abbricht.
  Eine Warnung ohne `-Werror` kann man übersehen oder ignorieren. Warnungen aber im Protokoll mitschreiben (E5),
  weil sie zeigen, was ein strengeres Setup abfangen würde. Hängt eng an E3.
- Wo genau muss der Hinweis stehen: in der Signatur der Funktion oder irgendwo im Aufrufpfad?
- Lesen: Cardelli Abschnitt 1 (Execution errors, Typed and untyped languages, Execution errors and safety).
- **Aus dem Pilot:** Vierte Klasse „still falsch“ vorläufig aufgenommen (CE ex3). Wie wird ein Fehler eingeordnet,
  der am Programmrand **ausdrücklich** verworfen wird (`.value.void` in der ersten Fassung von ex3b)?
  **Entschieden 2026-12-24 (Felix): kein neuer Fall.** `.value.void` ist eine Behandlung, nur eine schlechte: Sie verwirft den Fehler
  ausdrücklich. Lässt man sie weg, bricht das Kompilieren ab (`Found: EitherT[IO, NotFound, Unit]`, `Required: IO[Unit]`, geprüft),
  das ist Szenario 1 (Compile-Time). ex3b behandelt den Fehler jetzt mit `foldF` (Fehlermeldung), wie man es am Programmrand tun würde.
  Regel für die Beispielanwendung: Ein Fehler gilt als behandelt, wenn er zu einer festgelegten Antwort führt (HTTP-Status), gehört zu E4/E5.
  Unterschied zu Kyo: `KyoApp.run` nimmt unbehandeltes `Abort` an, `IOApp.Simple.run` verlangt `IO[Unit]`, CE erzwingt die Behandlung am Rand also beim Kompilieren.

### E3. Compiler-Einstellungen **Entschieden 2026-12-24 (Felix): Flag-Set aus der Kyo-README für alle Varianten**

`-Wvalue-discard`, `-Wnonunit-statement`, `-Wconf:msg=(unused.*value|discarded.*value|pure.*statement):error`.
Begründung: das, was die Doku empfiehlt (Kyo verlangt es, CE empfiehlt die Non-Unit-Warnung), keine eigene Wahl. In der Arbeit:
`thesis/04-methodology.typ`, Abschnitt „Compiler-Einstellungen“. Ergebnis ohne Flags zusätzlich protokollieren.
**`-language:strictEquality` ebenfalls für alle Varianten (Felix, 2026-12-24)**, weil Kyo es verlangt und der Vergleich gleich sein soll.
Kosten: `derives CanEqual` an verglichenen Typen. Weil die Domänentypen in allen Varianten gleich sind, meist gleicher Aufwand; Differenz bleibt,
Verhältnis verschiebt sich leicht. Deshalb `CanEqual`-Zeilen beim Code-Umfang getrennt ausweisen (wie Imports, Abschnitt 1.3).
Sensitivitätsanalyse: `test/flag-matrix.sh` kompiliert Pilot und Prüfprogramme mit jeder Einstellung einzeln.
**Ergebnis 2026-12-24** (40 Dateien × 6 Einstellungen, `test/flag-matrix-result.tsv`): Nur 7 Dateien ändern sich, alle von „kompiliert“ zu Compile-Fehler.
`-Wnonunit-statement` fängt F1/ex4 in allen drei Bibliotheken (6 Dateien), `-Wvalue-discard` nur Future F2 (wegen Rückgabetyp-Annotation).
`-language:strictEquality` ändert in keiner Datei etwas. Kyo-Set und Kyo-Set + strictEquality sind identisch.

- Ob ein ignoriertes `Either` beim Kompilieren auffällt, hängt von Flags ab, etwa Warnungen für verworfene Werte und `-Werror`.
- Die Flags müssen vor dem Messen feststehen und in allen Varianten gleich sein, sonst lässt sich das Ergebnis über die Flags steuern.
- Offen in diesem Zusammenhang auch `-Yexplicit-nulls` (Kommentar in `thesis/02-fundamentals.typ`).
- **Test 2026-12-24** (Scala 3.10.1, `-Wall` = alle Warnungen, darunter `-Wvalue-discard`, `-Wnonunit-statement`, `-Wunused:all`):
  - ex3 (`flatMap(_ => …)`): keine Warnung in Future, CE (auch ex3b) und Kyo. Das `_` verwirft den Wert ausdrücklich.
	Mit benanntem Parameter (`o => …`) warnt `-Wunused` („unused explicit parameter“).
  - ex4 (Effekt als Anweisung): ohne Flags keine Warnung, mit `-Wall` in allen drei Bibliotheken `unused value of type …`.
  - Kyo gibt mit `-Wall` zusätzlich „@nowarn annotation does not suppress any warnings“ aus, kompiliert aber auch mit `-Werror`.
  - Folge: Die Flags ändern nicht ex3, aber ex4. Sie bevorzugen keine Bibliothek, beeinflussen aber, wie viele Fehler früh auffallen.
  - **Alle Pilot-Dateien mit `-Wall -Werror` (2026-12-24):** Nur ex4 ändert sich, in allen drei Bibliotheken von still falsch
	(Future: unkontrolliert) zu Compile-Time. ex1 bleibt Compile-Time, ex2, ex3 und ex3b kompilieren unverändert.
  - **Üblich?** Im Typelevel-Ökosystem ja: sbt-tpolecat (v0.5.7, `tpolecat_sbt` in `thesis/candidates.bib`) setzt standardmäßig den
	„continuous integration mode“, der `-Werror` hinzufügt (README: „The default mode is the continuous integration mode“).
	Die Standard-Optionen (`ScalacOptions.default` in typelevel/scalac-options) enthalten u. a. `-Wvalue-discard`,
	`-Wnonunit-statement` und `-Wunused:*`. Wie verbreitet strenge Flags außerhalb von Typelevel sind, ist nicht belegt.
  - **Kyo verlangt die Flags:** README RC7 (Z. 50–55) nennt `-Wvalue-discard`, `-Wnonunit-statement` und
	`-Wconf:msg=(unused.*value|discarded.*value|pure.*statement):error` „required“, dazu `-language:strictEquality`. CE empfiehlt die
	Non-Unit-Warnung (Getting Started). Strenge Warnungen als Fehler sind also für beide Bibliotheken der dokumentierte Normalfall
	(`notes/typical-error-kinds.md`). Offen: `-language:strictEquality` für alle Varianten?
  - **Nachgeprüft 2026-12-24:**
	- CE empfiehlt nur die Warnung, nicht den Fehler: Getting Started „It is recommended to enable warnings for non-unit statements“,
	  FAQ „We recommend to enable the compiler warning -Wnonunit-statement“. Kein `-Werror`, kein `-Wconf`.
	- CE-Projekt-Template (`sbt new typelevel/ce3.g8`, verlinkt in Getting Started) bindet sbt-tpolecat ein: lokal ohne fatale Warnungen
	  (`VerboseMode`), in der CI mit `-Werror` (Umgebungsvariable `SBT_TPOLECAT_CI`), wahlweise immer.
	- Kyo verlangt von Nutzern das gezielte Set (README): nur die Discard-Warnungen werden per `-Wconf` zu Fehlern, nicht alle Warnungen.
	  Kyos eigener Build (RC7, `build.sbt`) nutzt dasselbe Set und zusätzlich `-Werror` für Scala 3.
	- Verbreitung sbt-tpolecat: 409 GitHub-Sterne (CE 2255, Kyo 833), im offiziellen CE-Template und in sbt-typelevel. Über kommerzielle Nutzung
	  gibt es keine belastbaren Zahlen.
	- Pilot mit dem Kyo-README-Set: identisch zu `-Wall -Werror` (nur ex4 wird Compile-Time).
  - **Vorschlag Claude (überarbeitet):** Hauptmessung mit dem Kyo-README-Set (`-Wvalue-discard -Wnonunit-statement` + `-Wconf:…:error`)
	in allen Varianten. Es ist das, was eine der Bibliotheken ausdrücklich verlangt und CE als Warnung empfiehlt, und es ist gezielt.
	`-Wall -Werror` geht über beide Dokus hinaus. Ursprünglicher Vorschlag war `-Wall -Werror`. Begründung: Die Flags kosten keinen Code, gelten
	für alle gleich, und ohne sie misst man eher die Aufmerksamkeit des Entwicklers als das Typsystem. Ergebnis ohne Flags
	zusätzlich protokollieren. Entscheidung `[offen]`; mit `-Werror` muss auch der gemessene Code warnungsfrei sein (Code-Umfang prüfen).
- Lesen: Doku zu den Compiler-Optionen von Scala 3. Welche Flags es genau gibt, gegen die Doku prüfen, nicht aus dem Gedächtnis.

### E4. Umgebungsfehler und Auslöser (Liste entschieden 2026-12-24, Stufen `[offen]`)

Recherche 2026-12-24 (Häufigkeit, Alternativen, Mechanismus Nebenläufigkeitskonflikt): `orga/review-2026-12-24-taxonomy.md` Abschnitt 3.

Pro Kategorie ein konkreter, für alle Varianten gleicher Auslöser und die Stufe, ab der er gilt. Braucht keine Literatur, nur die Fachlogik.

| Umgebungsfehler | möglicher Auslöser | ab Stufe |
| --- | --- | --- |
| Verbindungsabbruch | DB-Container stoppen | `[offen]` |
| ungültiger Request-Body (Exposé: „Serialisierungsfehler“) | ungültiger JSON-Body | `[offen]` |
| nicht gefundene Ressource (erwartetes Domänenergebnis) | unbekannte ID | `[offen]` |
| Nebenläufigkeitskonflikt | zwei gleichzeitige Updates mit **Versionsspalte** (Optimistic Locking → 409). Ohne sie gibt es bei Read Committed keinen Fehler | `[offen]` |
| Timeout | langsame Query, z. B. per `pg_sleep` | `[offen]` |
| **neu:** Constraint-Verletzung | z. B. doppelte Bestellnummer, `23505 unique_violation` | `[offen]` |
| **neu:** Connection-Pool erschöpft | Pool klein halten, Verbindungen belegen (HikariCP: `SQLException` nach `connectionTimeout`) | 5 (vorläufig) |

**Entschieden 2026-12-24 (Felix):** Serialisierungsfehler umbenannt, Konflikt per Versionsspalte, Constraint-Verletzung und Pool-Erschöpfung ergänzt.
In der Arbeit „repräsentativ je HTTP-/DB-Fehlerklasse“ begründen, nicht „am häufigsten“ (keine Studie belegt eine Rangfolge).

### E5. Ablauf und Protokoll **Entschieden 2026-12-24 (Felix): kleine Dateien + Test-Suite + Skript**

- Wer ordnet zu? Felix, nach schriftlicher Regel.
- In welcher Tabelle? Variante × Stufe × Umgebungsfehler × Entwicklerfehler → Klasse.
- Grenzfälle: **Vorschlag Claude:** protokollieren, nicht stillschweigend entscheiden.
- Werkzeug (**entschieden 2026-12-24**, niemand muss Code ändern, um Ergebnisse zu sehen): Entwicklerfehler als kleine Dateien, die eine Methode überschreiben;
  Runtime-Klassen per Test-Suite (munit), Compile-Time-Klassen per Skript wie `test/flag-matrix.sh`.
  **munit `compileErrors` scheidet aus:** geprüft 2026-12-24 (`test/munit-compile-errors-check/`), es meldet nur echte Typfehler,
  nicht die Fehler aus dem Flag-Set (F1 kompiliert als Datei nicht, `compileErrors` liefert trotzdem nichts).
- Folge für die Einbauregel: Ort und Signatur sind damit festgelegt (eine Methode überschreiben, Signatur wie im korrekten Code).
  Noch `[offen]`: „kleinste Änderung“ und eine Tabelle mit der Form je Entwicklerfehler und Bibliothek (nach der Fachlogik, 03.01.).
- Vorbild in der Literatur: Mutation Testing (Entwicklerfehler = Mutant, Klasse = wie er auffällt), Quelle in `src/` noch prüfen.
- Lesen: Abschnitt zur Validität bei Gao et al., optional Wohlin et al. (2012).

### E6. Zusammenspiel mit getypten Fehlern **Entschieden 2026-12-24 (Felix): CE in beiden Varianten messen**

Die Taxonomie muss mit beiden Antworten des Profs funktionieren: CE einmal mit `Throwable` und einmal mit `EitherT` (Abschnitt 5.1).
Wahrscheinlich ändert das nur, welche Varianten gemessen werden, nicht die Taxonomie selbst.
Pilot: `IO[Either]` (ex3) und `EitherT` (ex3b) landen in verschiedenen Klassen, beide Varianten zu messen ist also aussagekräftig.
Damit ist auch Abschnitt 5.1 vorerst entschieden: nicht auf den Prof warten, beide Varianten bauen und schauen, ob es zeitlich passt.
Zeitgrenze (bestätigt von Felix 2026-12-24): Liegt die Implementierung Ende Woche 5 (So 17.01.) hinter dem Plan, die `EitherT`-Variante nur
für Stufe 2 und 3 messen (dort entsteht der Transformer-Stapel) und das im Validitätsabschnitt nennen.

**Futures, entschieden 2026-12-24 (Felix): Variante B**, fehlgeschlagener Future mit Exception (`Future[Order]`), weil die Scala-Doku
genau das zeigt („we say that the Future was failed with that exception“, https://docs.scala-lang.org/overviews/core/futures.html, geprüft).
Der Pilot nutzte noch `Future[Either]`. Beleg dafür, dass man den Fehlertyp mit `EitherT` nachrüsten kann: Cats-Doku zu `EitherT` mit
Beispiel `Future[Either[String, Double]]` (https://typelevel.org/cats/datatypes/eithert.html, geprüft).
Hinweis: Der Beleg zeigt den *dokumentierten* Standard, nicht wie verbreitet er ist (keine Zahlen gefunden). Future + `EitherT` auch messen? **Entschieden 2026-12-24 (Felix): nein, nur erwähnen.** Es ist dieselbe `EitherT`-API wie bei CE, der Aufwand ist praktisch gleich und an der CE-Variante ablesbar.

### Auswertung: erzwungen oder nachrüstbar? (Felix 2026-12-24)

Für jede Kombination Umgebungsfehler × Entwicklerfehler soll die Auswertung (Kap. 6/7) Theorie und Praxis trennen:

1. **Erzwungen:** Macht die Bibliothek den Fehler in ihrer Standardform sichtbar, sodass der Entwickler ihn nicht weglassen kann
   (Compile-Time ohne eigenes Zutun)? Beispiel Pilot: Kyo ex1, Grenze: `KyoApp.run` nimmt `Abort[Any]` an.
2. **Nachrüstbar:** Lässt sich der Fehlertyp von Hand ergänzen, sodass der Fehler auffällt (z. B. `EitherT` bei Future und CE)?
   Dann: Wie viel Code kostet das? Messbar als Differenz Standard- gegen nachgerüstete Variante (Code-Umfang, Diff-Kennzahl, Abschnitte 1 und 2).
3. **Nimmt die Bibliothek den Aufwand ab?** Kyo kodiert Fehler grundlegend anders (Teil des Effekttyps, kein Transformer-Stapel).
   Frage: Fällt dort der Aufwand aus 2 weg, und zu welchem Preis (z. B. Signaturen, Handler)?
4. **Nicht erreichbar:** Fehler, die auch mit nachgerüstetem Typ nicht auffallen (Kandidaten: F7, F10, F11 fallen laut `test/error-kinds-check/` in allen Bibliotheken ohne Hinweis auf; mit nachgerüstetem Typ noch nicht geprüft),
   getrennt ausweisen. Sie zeigen die Grenze von Typsicherheit überhaupt.

Messfolge daraus: Standardvarianten (Future B, CE `Throwable`, Kyo) = Praxis; CE `EitherT` = nachgerüstet.

## 5. Was noch zu bedenken ist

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
