= Einleitung

// Einleitung: Motivation (Rohtext, Stichpunkte)
// Eigene Formulierung folgt. Ausgangsmaterial: Motivation im Exposé (src/expose/expose-scala-effect-systems.typ).

== Motivation

// Idee: Das Monad-Transformer-Problem als Umschreiben von bestehendem Code erklären.
// Quelle für das Problem: @kiselyov2013extensible, Praktiker-Sicht: @bogard_boilerplate.
// Die Aussage "Umschreiben = Kern des Problems" ist eigene Zuspitzung, vor dem Schreiben an den Quellen prüfen.

- Kommt zu einem Programm ein neuer Effekt hinzu (z. B. Parallelität zu bestehender Fehlerbehandlung),
  reicht es bei Monad-Transformern oft nicht, neuen Code zu schreiben.
- Bestehender Code muss umgeschrieben werden: Signaturen ändern sich (z. B. von `IO[A]` auf `EitherT[IO, E, A]`),
  Werte müssen in die neue Schicht gehoben werden (`liftF`, `rightT`).
- Genau dieses Umschreiben von bestehendem Code ist das Monad-Transformer-Problem, wie es sich im Alltag zeigt.
- Die Gesamtzahl der Codezeilen verdeckt das. Beispiel (ausgedacht, nur zur Veranschaulichung):

#table(
  columns: 5,
  [], [Stufe 2], [Stufe 3], [Gesamt], [Tatsächlich angefasst],
  [Kyo], [100], [110], [+10], [10 neue Zeilen],
  [Cats Effect], [100], [110], [+10], [10 neue + 30 umgeschriebene Zeilen],
)

- Beide wachsen um 10 Zeilen, der Aufwand unterscheidet sich aber um den Faktor vier.
- Deshalb misst diese Arbeit zusätzlich zur Gesamtzahl, wie viele Zeilen ein Übergang zwischen zwei Ausbaustufen
  hinzufügt und ändert (Diff-Kennzahl, Sub-Frage 3).
