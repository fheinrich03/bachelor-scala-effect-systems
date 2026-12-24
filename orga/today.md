Tagesplan Do 24.12.2026 (laut Kalender frei, Stand abends)

Heute erledigt:
- Pilot erweitert: ex3b (`EitherT`), ex4 (Effekt als Anweisung), Future-Variante für alle Szenarien, alles ausgeführt.
- E3-Test: `-Wall` ändert ex3 nicht, macht aber ex4 in allen drei Bibliotheken zu einer Warnung.
- Entschieden: E2.1 (`Throwable` ist kein Typ-Hinweis), E2.2 (Warnung nur mit `-Werror` = Compile-Time), E2.3 (`.value.void` kein neuer Fall, ex3b jetzt mit `foldF`), E6 (CE mit `Throwable` und mit `EitherT`).
- Rohtext Kap. 4 (Hypothese, Taxonomie, Pilot, Ordnerstruktur), Kyo-Einleitung in Kap. 2.

Falls heute noch Zeit ist (sonst Mo 28.12.):

1. notes/typical-error-kinds.md ansehen, Liste der Fehlerarten festlegen, dann E1 entscheiden (Tendenz: Variante C)
- Optionen und Vorschlag: method/evaluation-framework.md, Abschnitt 4, E1. Erklärung im Chat vom 24.12.
- Blockiert E4 und E5.

2. E3 entschieden: komplettes Flag-Set aus der Kyo-README (inkl. `-language:strictEquality`) für alle Varianten.

Mo 28.12.:
- Restliche Taxonomie-Entscheidungen, E4 und E5 grob.
- Cognitive Dimensions anfangen: Green & Petre 1996 und Clarke 2005 (S. 131f.), Quellen in src/expose/expose.bib.
- `for`/`flatMap`, `Either`, `EitherT` lesen.

Nebenbei offen:
- Antwort vom Prof (HTW-Postfach).
- Git: viele Änderungen seit dem 22.12. nicht committet, 2 Commits nicht gepusht.
