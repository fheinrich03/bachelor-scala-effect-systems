26-12-21 - Montag

- kyo vortrag (https://www.youtube.com/watch?v=QW8mAJr0Wso) mit notizen in notes/kyo-intro.md
  - pending type `A < S`, abort (getypte fehler), effect widening, unnested encoding (`map` statt `flatMap`)
  - unterschiede cats effect vs. kyo gesammelt, alte api aus dem vortrag gegen rc7 geprüft (`IO` → `Sync`, `Resource` → `Scope`)
- kyo-hello erweitert: `KyoApp` als main, kleiner crawler mit `Async.foreachDiscard` (parallel, concurrency 8)
- htw richtlinie zur abschlussarbeit gelesen (stand wise 26/27)
  - umfang ca. 50 seiten ohne anhang (nur empfehlung), sprache deutsch, ki-verzeichnis pflicht
  - format, ki-regeln und code-abgabe mit gutachter abstimmen
- mail an prof. gärtner geschickt: stand + absichten zu umfang, sprache, ki-nutzung, format (typst), code (github), updates alle 2 wochen + termin anfang januar
- todo.md: kalender bis 04.01. erstellt, todos für formalia (format, ki-abschnitt) ergänzt
- wertesystem v0 angefangen (method/evaluation-framework.md): code-umfang und diff-kennzahl
  - entschieden: maxColumn 80 (scalafmt default), zwei messungen (realistisch + normalisiert mit `unfold`),
    imports zählen + getrennt ausweisen, tests nicht zählen, diff = hinzugefügt + geändert (+ relativ),
    ein ordner pro stufe, boilerplate-ausdrücke zusätzlich zählen
  - test: gleiche funktion ergibt je nach tippstil 8 oder 12 zeilen, mit `unfold` immer 14
- thesis/01-introduction/motivation.typ angelegt: idee monad-transformer-problem = umschreiben von bestehendem code

26-12-22 - Dienstag

- ordnerstruktur umgebaut: notes/ (lernnotizen), method/ (wertesystem), orga/ (ki-protokoll, fragen an den prof, mails)
- ki-protokoll angelegt (orga/ai-usage.md), fragenliste für den prof und abweichungen vom exposé angelegt
- externe review-person: vorerst ersetzt durch belegpflicht (jedes muster mit offizieller doku belegen), als abweichung notiert
- quellen für metriken und taxonomie in candidates.bib: cardelli (type systems), gao et al. 2017 (to type or not to type)
- cardelli gelesen, notiz notes/type-systems-cardelli.md
  - trapped / untrapped / forbidden errors, safe, strongly / weakly checked, static vs. dynamic checking
- thesis/ auf eine datei pro kapitel umgestellt, main.typ mit deckblatt und verzeichnissen
- rohtext kap. 2: typsysteme (nach cardelli) und scala als grundlage, fachbegriffe englisch
- glossar angelegt (thesis/glossary.typ), cardelli-begriffe im originalwortlaut (noch umschreiben)
- taxonomie-entscheidungen e1–e6 als offene punkte in method/evaluation-framework.md

26-12-23 - Mittwoch

- methodik von gao et al. 2017 durchgearbeitet (wie sie bugs klassifizieren und zählen), als vorlage für die taxonomie
- ablauf der fehlerklassen-taxonomie und offene entscheidungen überlegt
- pilot-prototypen in test/taxonomy-pilot/: 3 szenarien je kyo und cats effect, ausgeführt und ergebnis notiert
  - ex1 fehler im typ, behandlung vergessen → beide compile-time
  - ex2 fehler nur als exception → beide runtime ohne hinweis
  - ex3 ergebnis ignoriert → kyo bricht ab (runtime mit typ-hinweis), ce gibt "bestellt" aus (still falsch)

26-12-24 - Donnerstag

- kyo fehlerbehandlung verstanden: `map` auf `A < S`, `Abort.run` vs. `Abort.recover`, currying, by-name
  (gegen readme und quellcode rc7 geprüft), in notes/kyo-intro.md notiert
- einleitung kyo in kap. 2 (programm bleibt beschreibung bis `run`)
- pilot erweitert: ex3b mit `EitherT` → kein absturz, "bestellt" erscheint nicht, fehler wird am ende mit `.value.void` verworfen
- erkenntnisse aus dem pilot
  - neue fehlerklasse "still falsch" (kein absturz, falsches ergebnis), vorläufig, als abweichung vom exposé notiert
  - ergebnis hängt von der kodierung ab (`Abort` vs. `Either` im `IO` vs. `EitherT`), muster pro bibliothek muss vorher feststehen
  - typsicherheit, code-umfang und fehler-spielraum sind nicht unabhängig → hypothese: kyo bietet mehr typsicherheit bei weniger code
- rohtext kap. 4 methodik: hypothese, taxonomie, pilot mit beispiel szenario 3, repository und ordnerstruktur
- github-repo als quelle in references.bib (repo noch privat, vor abgabe öffentlich machen)
- pilot erweitert: future-variante (ex1–ex3 wie ce mit `Future[Either]`), neues szenario ex4 (effekt als anweisung, nicht verkettet)
  - ex4: ce und kyo führen den effekt nie aus (still falsch), future lässt ihn unkontrolliert nebenher laufen
- compiler-flags getestet (e3): `-Wall` ändert ex3 nicht, macht ex4 aber in allen drei bibliotheken zur warnung
- entschieden: e2.1 `Throwable` ist kein typ-hinweis, e2.2 warnung zählt nur mit `-Werror` als compile-time, e2.3 `.value.void` ist kein neuer fall (ohne behandlung = compile-time wie ex1, ex3b jetzt mit `foldF`), e6 ce mit `Throwable` und mit `EitherT` messen (nicht auf prof warten)
- e1: tendenz variante c (umgebungsfehler × entwicklerfehler), fehler selbst einbauen, future als nullpunkt (wie untypisiertes js bei gao)
- recherche typischer entwicklerfehler (doku, issues, stack overflow) als beleg für "typisch" → notes/typical-error-kinds.md (noch ansehen)
  - kyo-readme nennt `-Wvalue-discard` und `-Wnonunit-statement` als fehler "required", ce empfiehlt sie → wichtig für e3
- e3 entschieden: flag-set aus der kyo-readme (`-Wvalue-discard`, `-Wnonunit-statement`, `-Wconf:…:error`) für alle varianten, begründung: empfehlung der doku, keine eigene wahl → kap. 4 „compiler-einstellungen“
- aktualitätsprüfung: je entwicklerfehler ein programm pro bibliothek in test/error-kinds-check/ (läuft)
- aktualitätsprüfung fertig: alle entwicklerfehler können in den gepinnten versionen auftreten (f3 nicht in ce, f2 in kyo nur teilweise), flags fangen fast nur f1
- e3 ergänzt: `-language:strictEquality` auch für alle, `CanEqual`-zeilen getrennt zählen
- flag-matrix (40 dateien × 6 einstellungen): nur f1/ex4 (`-Wnonunit-statement`) und future f2 (`-Wvalue-discard`) ändern sich, strictEquality ändert nichts
- e1 entschieden: variante c. begriffe festgelegt: umgebungsfehler (ursache außerhalb des programms) × entwicklerfehler (fehler im code), überall umbenannt, in kap. 4 definiert
- review-datei orga/review-2026-12-24-taxonomy.md: session-zusammenfassung, 16 entscheidungen, offene fragen (alle beantwortet)
- umgebungsfehler recherchiert (yuan 2014, liu 2019, dai 2018 u. a.): keine studie belegt "die häufigsten", aber falsche fehlerbehandlung im code ist die hauptursache von ausfällen → stützt umgebungsfehler × entwicklerfehler
- e4 entschieden: "serialisierungsfehler" → "ungültiger request-body", konflikt per versionsspalte (bei read committed sonst kein fehler), neu: constraint-verletzung, erschöpfter connection-pool (abweichung 3)
- future-kodierung: fehlgeschlagener future mit exception (beleg scala-doku), `EitherT` als nachrüstung nur erwähnt, nicht gemessen
- auswertung gliedern nach: erzwungen / nachrüstbar (mit codeaufwand) / nimmt die bibliothek es ab / nicht erreichbar → kap. 6
- e5 entschieden: entwicklerfehler als kleine dateien, test-suite für runtime, skript für compile-time; munit `compileErrors` getestet und verworfen (sieht flag-fehler nicht)
- programmrand getestet: kyo kompiliert mit unbehandeltem `Abort` in `KyoApp` (widerspricht readme), ce `IOApp` nicht → in kap. 4
- typelevel-blog (spiewak 2025): rät von `EitherT` mit nebenläufigkeit ab, empfiehlt cats mtl. entschieden: `EitherT` behalten, mtl erwähnen
- rohtext kap. 4 (testfälle mit gao und mutation testing als vorbild, umgebungsfehler, zuordnungsregeln, ablauf), kap. 6 (gliederung), kap. 7 (validität)
- quellen geprüft und aufgenommen: jia & harman 2011, yuan 2014, postgresql-doku, spiewak 2025, ieee 610.12 (kandidat)
- taxonomie bis auf einbauregel-tabelle und e4-stufen entschieden (beides nach der fachlogik)
