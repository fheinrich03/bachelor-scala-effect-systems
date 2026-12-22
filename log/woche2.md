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
