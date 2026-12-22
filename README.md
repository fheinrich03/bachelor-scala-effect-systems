# Bachelorarbeit: Scala Effect-Systems im Vergleich

**Futures, Cats Effect und Kyo nach Typsicherheit, Code-Umfang und Kombinierbarkeit von Effekten** (Arbeitstitel)

HTW Berlin, FB 4, Angewandte Informatik (B.Sc.) · Felix Heinrich
Erstgutachter: Prof. Dr.-Ing. Hendrik Gärtner · Zweitgutachter: Prof. Dr. Christian Herta
Bearbeitungsbeginn: 14.12.2026 · **Abgabe: 22.02.2027**  
Exposé: [`src/expose/expose-scala-effect-systems.pdf`](src/expose/expose-scala-effect-systems.pdf)

## Worum geht es

Kyo verspricht, das Monad-Transformer-Problem (Effekte wie Fehlerbehandlung und Nebenläufigkeit nur über
`EitherT`/`OptionT` kombinierbar) über algebraische Effekte (`A < S`) mit weniger Boilerplate als Cats Effect zu lösen.
Das ist bisher nur von Kyo selbst belegt. Die Arbeit prüft das mit eigenen Messungen.

**Forschungsfrage:** Wie unterscheiden sich Futures, Cats Effect und Kyo in Typsicherheit, Code-Umfang und
Kombinierbarkeit von Effekten, gemessen an einer identisch implementierten Beispielanwendung in fünf Ausbaustufen?

**Sub-Fragen:**

1. Absoluter Code-Umfang je Ansatz und Stufe (bei identischer Fachlogik)
2. Verteilung der Fehlerklassen je Ansatz und Stufe, besonders Cats Effect vs. Kyo
3. Zusätzlicher Code beim Übergang zwischen zwei Stufen, besonders Stufe 2 → 3 (Fehler + Nebenläufigkeit)
   und benötigte Monad-Transformer-Schichten
4. Bestätigt, relativiert oder widerlegt die Messung Kyos Boilerplate-Versprechen?
5. *(optional)* Ressourcen-Leck-Rate bei hartem Verbindungsabbruch, Cats Effect vs. Kyo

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

**Rahmenbedingungen:**

- Future ist der Nullpunkt. Die fehlende Cancellation wird nicht bewertet, Stufe 4 testet Timeout plus Umgang mit der Ressource.
- Stufe 5 wird zweimal gemessen: mit einem einfachen, für alle gleichen DB-Zugriff und mit der jeweils üblichen Bibliothek
  (doobie/skunk bzw. Kyos SQL-Modul).
- Kyo ist Release Candidate: Version zu Beginn fest pinnen.
- Bias-Gegenmaßnahmen: Kriterien und Taxonomie vor der Implementierung fixieren, externer Review durch eine
  Scala-erfahrene Person vor der finalen Messung, Abschnitt „Bedrohungen der Validität".

## Zeitplan

| Woche | Inhalt |
| --- | --- |
| 1–2 | Grundlagen, Wertesystem (Taxonomie, Rubrik) fixieren, technisches Setup, Review-Person anfragen |
| 3–6 | Fünf Ausbaustufen in allen drei Varianten, parallel Grundlagen- und Methodik-Kapitel |
| 5–7 | Entscheidung und ggf. Umsetzung des optionalen Resource-Safety-Tests |
| 7 | Externer Review |
| 8 | Finale Metrik-Erhebung |
| 9–10 | Auswertung, Diskussion, Fazit, Gesamtredaktion |

Genaue Wochenziele mit Datum: [`todo.md`](todo.md).

## Stand

Woche 1 (ab 14.12.2026): Einarbeitung in Scala, Cats Effect und Kyo. Tagesprotokoll in [`log/`](log/),
offene Aufgaben in [`todo.md`](todo.md).

## Struktur

| Ordner | Inhalt |
| --- | --- |
| `log/` | Wöchentliches Arbeitsprotokoll, eine Datei pro Woche, darin pro Tag was gemacht wurde |
| `thesis/` | Text der Arbeit (Typst), eine Datei pro Kapitel (`01-introduction.typ` …), dazu `references.bib` (zitiert) und `candidates.bib` (mögliche Quellen) |
| `notes/` | Lernnotizen zu Scala, Cats Effect und Kyo (nur `.md`), Bilder in `notes/images/` |
| `method/` | Wertesystem und Messmethodik, vor der Implementierung fixiert |
| `orga/` | Organisation: KI-Protokoll, Plan-Review, Tagesplan, Mails an Betreuer |
| `test/` | Prototyp-Setups zum Ausprobieren |
| `src/` | Quellen: eigene Dokumente (z. B. Exposé) und Literatur. Nur lesen |

Weitere Dateien: [`todo.md`](todo.md) (offene Aufgaben), [`ai-context.md`](ai-context.md) (Index für KI-Agenten).
