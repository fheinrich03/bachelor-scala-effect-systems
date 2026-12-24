= Diskussion

== Bedrohungen der Validität

// Rohfassung (Stichpunkte aus den Entscheidungen vom 2026-12-24), Gliederung später nach Wohlin et al. (2012).

- *Konstruierte statt echter Fehler:* Die Entwicklerfehler sind gezielt eingebaut, nicht aus echten
  Projekten entnommen wie bei #cite(<gao_bird_barr_2017>, form: "prose"). Die Aussage lautet deshalb
  „x von y typischen Entwicklerfehlern“, nicht „x % der Bugs“.
- *„Typisch“ ohne Häufigkeit:* Die Entwicklerfehler sind durch Doku, Issues und Stack Overflow belegt,
  aber nicht nach Häufigkeit gewichtet. Dasselbe gilt für die Umgebungsfehler (@environment-failures).
  Die Studie von #cite(<yuan_2014>, form: "prose") betrifft verteilte Systeme, nicht einen einzelnen
  HTTP-Dienst.
- *Dokumentiert heißt nicht verbreitet:* Jede Variante folgt der Dokumentation der Bibliothek, etwa
  Futures mit Exceptions (@error-encoding). Wie verbreitet ein Muster in der Praxis ist, ist damit
  nicht belegt.
- *Compiler-Einstellungen:* Das Ergebnis hängt bei einem Entwicklerfehler von den Einstellungen ab;
  deshalb wird auch ohne sie gemessen (@compiler-flags).
- *`EitherT` und Nebenläufigkeit:* Typelevel rät davon ab, `EitherT` mit Bibliotheken für
  Nebenläufigkeit zu kombinieren @spiewak_2025_mtl. Die Ergebnisse der `EitherT`-Variante ab Stufe 3
  zeigen deshalb ein Muster, das die Entwickler der Bibliothek selbst nicht empfehlen.
- *Zweite Cats-Effect-Variante:* Falls die Zeit nicht reicht, wird die Variante mit `EitherT` nur in
  Stufe 2 und 3 gemessen.
// Zeitgrenze E6: Ende Woche 5 (So 17.01.) entscheiden. Weitere Punkte: Belegpflicht statt externem Review
// (method/expose-deviations.md 1), Bibliotheksfehler in Kyo RC7 (notes/typical-error-kinds.md, ungeprüft).
