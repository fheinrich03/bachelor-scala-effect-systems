# Abweichungen vom Exposé

Liste aller Punkte, an denen das Vorgehen vom Exposé (`src/expose/expose-scala-effect-systems.typ`) abweicht.
Gültige Einträge müssen in der Arbeit erwähnt werden (Methodik-Kapitel bzw. „Bedrohungen der Validität“).
Status: **gilt** · **vorläufig** (kann sich noch ändern) · **entfällt** (doch wie im Exposé umgesetzt, nicht erwähnen).

## 1. Belegpflicht statt externem Review

- **Status:** vorläufig (seit 2026-12-22). Entfällt, falls doch eine Review-Person gefunden wird. Mit Prof. Gärtner zu klären (`orga/supervisor-questions.md`).
- **Exposé:** Externer Review-Schritt vor der finalen Metrik-Erhebung durch eine unabhängige, Scala-erfahrene Person,
  als „stärkste Einzelmaßnahme gegen Bewertungs-Bias“ (Abschnitt Bias-Gegenmaßnahmen, Zeitplan Woche 7).
- **Stattdessen:** Jedes bibliotheksspezifische Konstrukt wird mit offizieller Doku oder offiziellen Beispielen
  in der gepinnten Version belegt (Belegtabelle). Details: `method/evaluation-framework.md` Abschnitt 3.
- **Grund:** Keine Scala-erfahrene Person persönlich bekannt. Belege machen „idiomatisch“ für jeden Leser nachprüfbar.
- **In der Arbeit erwähnen:** Methodik (Entscheidung und Begründung), Validität (Doku zeigt nicht immer den kürzesten Weg;
  Konstrukte ohne Beleg nennen; ein unabhängiger Blick auf den Code fehlt).

## 2. Vierte Fehlerklasse „still falsch“

- **Status:** vorläufig (seit 2026-12-24). Hängt an E2 (`method/evaluation-framework.md` Abschnitt 4), mit Prof. Gärtner zu besprechen (`orga/supervisor-questions.md`, Punkt Wertesystem).
- **Exposé:** Drei Fehlerklassen: Compile-Time, Runtime mit Typ-Hinweis, Runtime ohne Hinweis.
- **Stattdessen:** Zusätzlich die Klasse „still falsch“: kein Absturz, falsches Ergebnis.
- **Grund:** Im Pilot (`test/taxonomy-pilot/cats-effect/ex3_result_ignored.scala`) wird ein Fehler, der im Typ steht (`IO[Either[…]]`),
  stillschweigend verworfen. Das Programm läuft fehlerfrei durch und liefert ein falsches Ergebnis. Keine der drei Klassen passt.
- **In der Arbeit erwähnen:** Methodik (Abschnitt Pilot und Fehlerklassen-Taxonomie, `thesis/04-methodology.typ`).
