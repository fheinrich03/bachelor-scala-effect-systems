= Auswertung

// Gliederung der Typsicherheit (Felix 2026-12-24, method/evaluation-framework.md Abschnitt 4
// „Auswertung: erzwungen oder nachrüstbar?“). Stichpunkte, Text folgt nach der Messung.

== Typsicherheit

Für jede Kombination aus Umgebungsfehler und Entwicklerfehler trennt die Auswertung Theorie und Praxis:

+ *Erzwungen:* Macht die Bibliothek den Fehler in ihrer üblichen Form sichtbar, sodass der Entwickler
  ihn nicht weglassen kann?
+ *Nachrüstbar:* Lässt sich der Fehlertyp von Hand ergänzen, etwa mit `EitherT` bei Futures und Cats
  Effect, sodass der Fehler auffällt? Wie viel Code kostet das?
+ *Abgenommen:* Nimmt eine Bibliothek diesen Aufwand ab, weil sie Fehler grundlegend anders kodiert,
  wie Kyo mit `Abort` im Effekttyp? Was kostet das stattdessen?
+ *Nicht erreichbar:* Welche Entwicklerfehler fallen in keiner Bibliothek auf, auch mit ergänztem
  Fehlertyp nicht?
// Kandidaten für 4: F7, F10, F11 (test/error-kinds-check/), mit nachgerüstetem Typ noch nicht geprüft.
// Vorbefund (test/error-kinds-check/, 2026-12-24, keine Messung): Auch Kyo zeigt F5, F6, F7, F10, F11 nur zur Runtime ohne
// Hinweis oder still falsch; das Flag-Set fängt in allen Bibliotheken fast nur F1. Spricht gegen einen großen Vorsprung
// von Kyo bei diesen Entwicklerfehlern (Ausgangshypothese, Kap. 4). In der Messung bestätigen oder widerlegen.
// Den Aufwand für 2 an der Differenz CE-Throwable gegen CE-EitherT ablesen (Code-Umfang, Diff-Kennzahl).
