# Bachelorarbeit: Scala Effect-Systems im Vergleich

**Futures, Cats Effect und Kyo nach Typsicherheit, Code-Umfang und Kombinierbarkeit von Effekten** (Arbeitstitel)

HTW Berlin, FB 4, Angewandte Informatik (B.Sc.) · Felix Heinrich
Erstgutachter: Prof. Dr.-Ing. Hendrik Gärtner · Zweitgutachter: Prof. Dr. Christian Herta
Exposé: [`src/expose-scala-effect-systems.pdf`](src/expose-scala-effect-systems.pdf)

## Worum geht es

Kyo verspricht, das Monad-Transformer-Problem (Effekte wie Fehlerbehandlung und Nebenläufigkeit nur über
`EitherT`/`OptionT` kombinierbar) über algebraische Effekte (`A < S`) mit weniger Boilerplate als Cats Effect zu lösen.
Das ist bisher nur von Kyo selbst belegt. Die Arbeit prüft das mit eigenen Messungen.

**Forschungsfrage:** Wie unterscheiden sich Futures, Cats Effect und Kyo in Typsicherheit, Code-Umfang und
Kombinierbarkeit von Effekten, gemessen an einer identisch implementierten Beispielanwendung in fünf Ausbaustufen?

## Vorgehen

Ein HTTP-Dienst mit PostgreSQL (Docker Compose, minimales `orders`-Schema) wird dreimal gebaut
(Futures, Cats Effect, Kyo) und in fünf Stufen erweitert:

1. Sequenzielle Komposition
2. Fehlerbehandlung
3. Parallele Ausführung
4. Timeout/Abbruch
5. Ressourcen-Management

**Metriken je Stufe und Ansatz:**

- Code-Umfang: Codezeilen, normalisiert via scalafmt/cloc
- Typsicherheit: Fehlerklassen-Taxonomie (compile-time / runtime mit Typ-Hinweis / runtime ohne Hinweis)
- Kombinierbarkeit: Diff-/Boilerplate-Kennzahl zwischen aufeinanderfolgenden Stufen
- Qualitativ: Cognitive-Dimensions-Rubrik

Optional: Resource-Safety-Testfall (harter DB-Verbindungsabbruch über Toxiproxy) für Cats Effect vs. Kyo.

## Struktur

| Ordner | Inhalt |
| --- | --- |
| `log/` | Wöchentliches Arbeitsprotokoll, eine Datei pro Woche, darin pro Tag was gemacht wurde |
| `notes/` | Recherche, Erkenntnisse, Erfahrungen |
| `test/` | Prototyp-Setups zum Ausprobieren |
| `src/` | Quellen: eigene Dokumente (z. B. Exposé) und Literatur. Nur lesen |
