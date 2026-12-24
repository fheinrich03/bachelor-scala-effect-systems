# Review: Session 2026-12-24 (Taxonomie, Pilot, Entwicklerfehler)

Zum Durchlesen für Felix. Erstellt mit Claude Code am 2026-12-24. Alle Punkte verweisen auf die Datei, in der sie stehen.
Reihenfolge: 1. Kontext → 2. Entscheidungen prüfen → 3. Recherche Umgebungsfehler → 4. offene Fragen → 5. was sonst noch auffiel.

## 1. Session-Kontext

Ausgangspunkt war der Pilot zur Fehlerklassen-Taxonomie (`test/taxonomy-pilot/`, Kyo und CE). Daraus wurde in dieser Session:

- **Text der Arbeit:** Kyo-Einleitung in Kap. 2 (`A < S` vor dem Beispiel eingeführt). Kap. 4 als Rohtext: Ausgangshypothese, Ziel der Taxonomie
  mit den Begriffen Umgebungsfehler/Entwicklerfehler, vier Fehlerklassen, Compiler-Einstellungen, Pilot mit Beispiel Szenario 3, Ergebnisse,
  Repository und Ordnerstruktur. Repo als Quelle `thesis_repo`.
- **Pilot erweitert:** Future-Variante, ex3b (`EitherT`, jetzt mit `foldF` behandelt), ex4 (Effekt als Anweisung). Ergebnis: neue Klasse
  „still falsch“ (vorläufig), Ergebnis hängt von der Kodierung ab (`Either` im `IO` vs. `EitherT` vs. `Abort`).
- **Methode der Taxonomie geklärt:** Testfall = Umgebungsfehler × Entwicklerfehler (Variante C). Vergleich wie bei Gao et al.:
  Future als Nullpunkt (wie untypisiertes JavaScript), Wert = wie viele typische Entwicklerfehler CE und Kyo früher/sichtbarer machen und was das an Code kostet.
- **„Typisch“ belegt:** Recherche in Doku, Issues und Stack Overflow → 12 Entwicklerfehler F1–F12 mit Belegstärke (`notes/typical-error-kinds.md`).
  Feste Liste: F1, F2, F3, F4, F6, F7, F10, F11, F5 unter Vorbehalt.
- **Aktualität geprüft:** 27 Programme (9 Entwicklerfehler × 3 Bibliotheken) in `test/error-kinds-check/`, alle auf den gepinnten Versionen ausgeführt.
- **Compiler-Flags:** Doku von CE und Kyo nachgeprüft, Flag-Set der Kyo-README für alle Varianten, Sensitivitätsanalyse `test/flag-matrix.sh`
  (40 Dateien × 6 Einstellungen).
- **Orga:** Log 22.–24.12. nachgetragen, `todo.md` und `orga/today.md` aktualisiert, 6 Commits gepusht.

## 2. Entscheidungen (bitte prüfen)

Alle am 2026-12-24 von Felix getroffen, Details in `method/evaluation-framework.md` Abschnitt 4, falls nicht anders angegeben.

| #   | Entscheidung               | Inhalt                                                                                                                                                                                                                                    | Dokumentiert in                                                   |
| --- | -------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------- |
| 1   | Vierte Fehlerklasse        | „still falsch“ (kein Absturz, falsches Ergebnis), **vorläufig**, Abweichung vom Exposé                                                                                                                                                    | Kap. 4, `method/expose-deviations.md` Abschnitt 2                 |
| 2   | Ausgangshypothese          | Kyo bietet mehr Typsicherheit und weniger Raum für Entwicklerfehler bei weniger Code. Pilot zeigt nur, dass die Kriterien zusammenhängen                                                                                                  | Kap. 4                                                            |
| 3   | E1                         | Variante C: Testfall = Umgebungsfehler × Entwicklerfehler, Fehler selbst eingebaut, Future als Nullpunkt                                                                                                                                  | Wertesystem E1                                                    |
| 4   | Begriffe                   | **Umgebungsfehler** (Ursache außerhalb des Programms) und **Entwicklerfehler** (Fehler im Code), in Kap. 4 kurz definiert                                                                                                                 | Kap. 4, Wertesystem Abschnitt 4                                   |
| 5   | Liste der Entwicklerfehler | F1, F2, F3, F4, F6, F7, F10, F11 + F5 unter Vorbehalt; nicht: F8, F9 (nur Leistung), F12 (nur eine Bibliothek). Bedingung: muss in den gepinnten Versionen auftreten können (erfüllt)                                                     | `notes/typical-error-kinds.md`                                    |
| 6   | E2.1                       | Das allgemeine `Throwable` in `IO`/`Future` zählt **nicht** als Typ-Hinweis                                                                                                                                                               | Wertesystem E2                                                    |
| 7   | E2.2                       | Eine Warnung zählt nur als Compile-Time, wenn das Kompilieren mit den festgelegten Flags abbricht                                                                                                                                         | Wertesystem E2                                                    |
| 8   | E2.3                       | `.value.void` ist kein neuer Fall: ohne Behandlung = Compile-Time wie ex1. Regel: ein Fehler gilt als behandelt, wenn er zu einer festgelegten Antwort führt                                                                              | Wertesystem E2, Kap. 4                                            |
| 9   | E3                         | Flag-Set der Kyo-README für **alle** Varianten: `-Wvalue-discard`, `-Wnonunit-statement`, `-Wconf:…:error`, `-language:strictEquality`. Begründung: Empfehlung der Doku, keine eigene Wahl. Ergebnis ohne Flags zusätzlich protokollieren | Kap. 4 „Compiler-Einstellungen“                                   |
| 10  | Code-Umfang                | `CanEqual`-Zeilen getrennt ausweisen (wie Imports)                                                                                                                                                                                        | Wertesystem 1.3                                                   |
| 11  | E6 / getypte Fehler        | CE in beiden Varianten messen (`Throwable` und `EitherT`), nicht auf den Prof warten. Zeitgrenze: Ende Woche 5 nur noch Stufe 2 und 3 mit `EitherT`                                                                                       | Wertesystem E6, `orga/supervisor-questions.md`                    |
| 12  | E4 Umgebungsfehler         | „Serialisierungsfehler“ → „ungültiger Request-Body“, Konflikt per Versionsspalte, neu: Constraint-Verletzung, Pool-Erschöpfung                                                                                                            | Wertesystem E4, `method/expose-deviations.md` Abschnitt 3         |
| 13  | Zeitgrenze E6              | bestätigt: Ende Woche 5 hinter Plan → `EitherT` nur Stufe 2 und 3                                                                                                                                                                         | Wertesystem E6                                                    |
| 14  | Future-Kodierung           | B: fehlgeschlagener Future mit Exception, belegt mit Scala-Doku; `EitherT` als Nachrüstung nur erwähnt, nicht gemessen (gleiche API wie CE)                                                                                               | Kap. 4 „Kodierung der Fehler“, Wertesystem E6                     |
| 15  | Auswertungsfragen          | erzwungen / nachrüstbar (mit Codeaufwand) / nimmt die Bibliothek es ab / nicht erreichbar                                                                                                                                                 | Wertesystem Abschnitt 4 „Auswertung: erzwungen oder nachrüstbar?“ |
| 16  | E5 Protokoll               | Entwicklerfehler als kleine Dateien (eine Methode überschrieben), Runtime per munit-Test-Suite, Compile-Time per Skript; munit `compileErrors` geprüft und verworfen                                                                      | Wertesystem E5, `test/munit-compile-errors-check/`                |

## 3. Recherche: Umgebungsfehler aus dem Exposé

Das Exposé nennt die fünf ausdrücklich eine „vorläufige, nicht abschließende Liste erwarteter Fehlerkategorien“ (Abschnitt Methodik).
Änderungen sind also gedeckt, müssten aber als Abweichung bzw. Präzisierung notiert werden.

Recherche mit einem Sub-Agenten am 2026-12-24. ✓ = von Claude an der Quelle nachgeprüft.

**Kurzfazit:** Die fünf sind vertretbar und lassen sich sauber HTTP-Klassen zuordnen (400, 404, 409, 503/500, 504). **Keine Studie belegt aber, dass es
„die häufigsten“ sind.** Die Studien belegen den **Mechanismus**: Ein externer Fehler wird zum Ausfall, weil seine Behandlung im Code falsch ist.
Das stützt genau das Design „Umgebungsfehler × Entwicklerfehler“. In der Arbeit deshalb „repräsentativ je HTTP-/DB-Fehlerklasse“ sagen, nicht „am häufigsten“.

**Was die Studien zeigen** (alle zu verteilten Systemen und Cloud-Diensten, nicht zu einzelnen CRUD-Diensten; die Übertragung ist eine Schlussfolgerung):

- Yuan et al., OSDI 2014 ✓, https://files.usenix.org/s3fs-public/cdn/osdi14-paper-yuan.pdf: „almost all (92%) of the catastrophic system failures are the result
  of incorrect handling of non-fatal errors explicitly signaled in software.“ In 35 % ist der Handler trivial falsch (leer, nur Log, zu allgemein).
- Liu et al., HotOS 2019 ✓, https://people.cs.uchicago.edu/~shanlu/paper/hotos19_azure.pdf (112 schwere Azure-Vorfälle): häufigste Ursache „incorrect or missing
  detection and handling of component failures (31 %)“; Timing-Bugs 13 %, oft bei Zugriffen auf persistente Ressourcen.
- Dai et al., IC2E 2018 ✓, https://tingdai.github.io/files/understanding_IC2E18.pdf (156 Timeout-Bugs): 81 % durch falsche oder fehlende Timeouts,
  „60% timeout bugs do not produce any error message“.
- Gunawi et al., SoCC 2014 (https://ucare.cs.uchicago.edu/pdf/socc14-cbs.pdf): Fehlerbehandlung 18 % der Issues, „large number of timeout issues“.
  Gunawi et al., SoCC 2016 (https://www.ece.iastate.edu/~mai/docs/papers/2016_SoCC_COS.pdf): Netzwerk 15 %, Last 9 % der Ausfälle mit bekannter Ursache.
- Lou et al., NSDI 2020 (https://www.cs.jhu.edu/~chlou/paper/omegagen-nsdi20.pdf): bei Teilausfällen sind „uncaught errors, indefinite blocking, and buggy
  error handling“ die drei häufigsten Ursachen (48 %).
- Google SRE Book, Kap. 22 (https://sre.google/sre-book/addressing-cascading-failures/): „The most common cause of cascading failures is overload.“

**Bewertung je Umgebungsfehler:**

| Umgebungsfehler                         | Beleg                                                                     | Empfehlung                                                                                                                                                                                                                                                    |
| --------------------------------------- | ------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Verbindungsabbruch                      | stark (Netzwerk 15 %, nicht behandelte Komponentenfehler 31 %, Yuan 92 %) | behalten                                                                                                                                                                                                                                                      |
| Serialisierungsfehler (ungültiges JSON) | nur als Kategorie (HTTP 400), keine Häufigkeitsdaten                      | behalten, aber **umbenennen** in „ungültiger Request-Body“: „serialization failure“ ist in PostgreSQL etwas anderes (SQLSTATE 40001)                                                                                                                          |
| nicht gefunden                          | nur als Kategorie (HTTP 404)                                              | behalten, aber als **erwartetes Domänenergebnis** kennzeichnen. Es ist eher ein normaler Fall der Fachlogik als ein Fehler der Umgebung                                                                                                                       |
| Nebenläufigkeitskonflikt                | mittel (Timing-Bugs 13 %)                                                 | behalten, aber **Mechanismus festlegen:** Bei PostgreSQLs Standard Read Committed gibt es **keinen Fehler** ✓, das zweite Update wartet und überschreibt still. Entweder Versionsspalte (→ 409) oder Isolation Serializable (→ SQLSTATE 40001 + Wiederholung) |
| Timeout                                 | am stärksten belegt (Dai, Liu, Gunawi, SRE)                               | behalten. Achtung: `statement_timeout` ist in PostgreSQL standardmäßig aus (0)                                                                                                                                                                                |

**Mögliche Ergänzungen:**

| Kandidat | Bewertung |
| --- | --- |
| Constraint-Verletzung (z. B. `23505 unique_violation`) | **hinzufügen:** billig, passt zu „Bestellung anlegen“, prüft ob ein DB-Fehler in einen Domänenfehler übersetzt wird. Keine Häufigkeitsdaten |
| Connection-Pool erschöpft (HikariCP: `SQLException` nach `connectionTimeout`, Standard 30 s) | **hinzufügen oder als Folge nutzen:** zeigt F11 (Ressource nicht freigegeben) unter Last, passt zu Stufe 5 |
| Validierung / Geschäftsregel (HTTP 422) | optional, oder mit „ungültiger Request-Body“ zusammenlegen |
| hängender Dienst / Teilausfall | in Timeout aufnehmen (langsame Abfrage als „hängt“) |
| Überlast / Rate Limiting (429/503) | weglassen, in einem einzelnen Dienst kaum sinnvoll nachzustellen |
| Authentifizierung (401/403) | weglassen, außerhalb des Umfangs der Bestellungen |

Nicht gefunden: eine empirische Rangfolge von 400/404/409/422 in echten REST-APIs. Aué et al. (ICSE-SEIP 2018, Adyen-API) war nur als Abstract zugänglich.
Weitere Quellen (RFC 9110, PostgreSQL-Fehlercodes, HikariCP) im Bericht des Sub-Agenten, zusammengefasst in dieser Tabelle.

## 4. Offene Fragen

| # | Frage | Empfehlung Claude |
| --- | --- | --- |
| A | **E4:** Liste **entschieden 2026-12-24** (umbenannt, Versionsspalte, + Constraint-Verletzung, + Pool-Erschöpfung). Offen: ab welcher Stufe, welcher Entwicklerfehler zu welchem Umgebungsfehler passt | nach der Fachlogik (03.01.) |
| B | **Einbauregel:** Ort und Signatur durch E5 festgelegt. Offen: „kleinste Änderung“, Tabelle der Formen je Entwicklerfehler und Bibliothek | nach der Fachlogik (03.01.) |
| C | ~~E5~~ **entschieden 2026-12-24:** kleine Dateien pro Entwicklerfehler + Test-Suite (Runtime) + Skript (Compile-Time); `compileErrors` scheidet aus | – |
| D | ~~Future-Kodierung~~ **entschieden 2026-12-24: B** (Exception), in Kap. 4 „Kodierung der Fehler“ mit Beleg. Future + `EitherT` nicht messen, nur erwähnen (entschieden) | – |
| E | ~~Glossar~~ **entschieden 2026-12-24: nein** | – |
| F | ~~Mutation Testing~~ **erledigt:** Jia & Harman 2011 geprüft, in Kap. 4 zitiert | – |
| G | ~~mistake/fault/failure~~ **erledigt:** IEEE Std 610.12-1990 geprüft, in `candidates.bib` | – |
| H | ~~Zeitgrenze E6~~ **bestätigt 2026-12-24** | – |
| I | **Cats MTL statt `EitherT`?** Typelevel-Blog (Spiewak 2025) empfiehlt für eigene Fehlertypen Cats MTL 1.6.0 „without requiring complex monad transformers“ | `EitherT` behalten (Kern der Forschungsfrage), MTL in Kap. 2/7 als neueren Weg erwähnen, nicht messen |

## 5. Was sonst noch auffiel (bisher nirgends als Aufgabe notiert)

- ✓ erledigt (Test `test/program-boundary-check/`, Kap. 4): **Kyo widerspricht sich selbst:** README „an error path left unhandled does not compile“, aber `KyoApp.run` nimmt `Abort[Any]` an (Pilot ex3).
  Guter Beleg für die Arbeit (Diskussion oder Kyo-Grundlagen). Steht nur in `notes/typical-error-kinds.md`.
- **CE ist am Programmrand strenger als Kyo:** `IOApp` verlangt `IO[Unit]`, ein unbehandelter `EitherT`-Fehler kompiliert nicht; bei Kyo schon.
  Steht in Kap. 4 (ex3b), gehört später in die Auswertung.
- ✓ als Vorbefund in Kap. 6 notiert: **Für die Hypothese relevant:** Auch Kyo ist bei F5, F6, F7, F10 und F11 still falsch bzw. ohne Hinweis. Die Flags fangen in allen Bibliotheken
  fast nur F1. Das spricht gegen einen großen Vorsprung von Kyo bei diesen Entwicklerfehlern und sollte in die Auswertung.
- ✓ erledigt (Kap. 4 und 7): **`EitherT` und Nebenläufigkeit:** Typelevel-Blog (Spiewak, 2025): `EitherT` mit Nebenläufigkeit/fs2 „generally not advisable“. Betrifft E6 direkt
  (CE-`EitherT`-Variante ab Stufe 3). Steht nur in der Notiz (F12), nicht in E6 und nicht bei den Betreuerfragen.
- **Bibliotheksfehler in Kyo RC7** (#2234, #1991, #1990, offene Issues): Bedrohung der Validität. Steht nur in der Notiz, noch nicht nachgeprüft.
- **Zitate der Sub-Agenten** ohne ✓ in `notes/typical-error-kinds.md` vor dem Zitieren prüfen.
- **Exit-Code von `scala-cli compile`** war in den Läufen auch bei Fehlern 0. Messskripte müssen die Ausgabe auswerten (im Skript berücksichtigt).
- **Ordnerstruktur in Kap. 4** nennt `test/` allgemein; `test/error-kinds-check/` und `test/flag-matrix.sh` sind neu. Ggf. ergänzen.
- **Exposé-Abgleich:** Variante C (Entwicklerfehler einbauen) und die Flags sind Präzisierungen, keine Abweichungen. Das Exposé legt nicht fest,
  wie Fehler ausgelöst werden. Nur „still falsch“ ist als Abweichung eingetragen.
