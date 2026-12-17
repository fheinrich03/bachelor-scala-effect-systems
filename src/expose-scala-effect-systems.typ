// Exposé zur Bachelorarbeit -- Scala Effect-Systems im Vergleich: Futures,
// Cats Effect und Kyo
// Self-contained Typst source -- kein Hochschul-Template, keine Logos.
//
// Quellen in expose.bib groesstenteils per /beleg-check gegengeprueft, siehe
// Kommentare direkt in der .bib-Datei.

#let autor = "Felix Heinrich"
#let matrikelnummer = "593933"
#let erstgutachter = "Prof. Dr.-Ing. Hendrik Gärtner"
#let zweitgutachter = "Prof. Dr. Christian Herta"
#let arbeitstitel = "Scala Effect-Systems im Vergleich: Futures, Cats Effect und Kyo nach Typsicherheit, Code-Umfang und Kombinierbarkeit von Effekten"

#set document(
  title: arbeitstitel,
  author: autor,
)
#set text(lang: "de", size: 11pt)
#set par(justify: false, leading: 0.65em)
#set heading(numbering: none)
#show link: it => box(it)

// -----------------------------------------------------------------------
// Titelseite -- ohne Kopf-/Fußzeile, ohne Seitenzahl
// -----------------------------------------------------------------------
#set page(
  paper: "a4",
  margin: (left: 3cm, right: 2.5cm, top: 2.5cm, bottom: 2.5cm),
  numbering: none,
  header: none,
  footer: none,
)

#align(center)[
  Hochschule für Technik und Wirtschaft Berlin \
  Fachbereich 4 -- Informatik, Kommunikation und Wirtschaft \
  Studiengang Angewandte Informatik (B.Sc.)

  #v(4cm)

  #text(size: 22pt, weight: "bold")[#arbeitstitel]

  #v(0.3cm)
  #text(size: 11pt, style: "italic")[(Arbeitstitel)]

  #v(1cm)
  #text(size: 16pt)[Exposé zur Bachelorarbeit]

  #v(1fr)

  #grid(
    columns: (auto, auto),
    column-gutter: 1em,
    row-gutter: 0.6em,
    align: (right, left),
    [*Eingereicht von*], [#autor],
    [*Matrikelnummer*], [#matrikelnummer],
    [*Erstgutachter*], [#erstgutachter],
    [*Zweitgutachter*], [#zweitgutachter],
    [*Datum*], [24. Oktober 2026],
  )
  #v(2cm)
]

#pagebreak()

// -----------------------------------------------------------------------
// Hauptteil des Dokuments -- Kopf-/Fußzeile ab hier, Seitenzahl ab 1
// -----------------------------------------------------------------------
#set page(
  numbering: "1",
  header: context {
    set text(size: 9pt)
    grid(
      columns: (1fr, 1fr),
      align(left)[Exposé zur Bachelorarbeit],
      align(right)[#autor],
    )
    v(-0.3em)
    line(length: 100%, stroke: 0.4pt)
  },
  footer: context align(center, text(size: 9pt)[#counter(page).display()]),
)
#counter(page).update(1)

= Einleitung

== Motivation und Problemstellung

In der Scala-Programmierung gibt es mehrere Wege für asynchrone,
nebenläufige Programmierung mit Fehlerbehandlung. Ein zentrales Ärgernis
dabei ist das Monad-Transformer-Problem: Effekte wie Fehlerbehandlung und
Nebenläufigkeit lassen sich in Scala nicht ohne Zusatzkonstrukte wie
`EitherT`/`OptionT` kombinieren -- akademisch seit
#cite(<kiselyov2013extensible>, form: "prose") beschrieben und auch von
Praktikern außerhalb der akademischen Literatur als reales
Boilerplate-Ärgernis bestätigt @bogard_boilerplate. Die Standardbibliothek
bietet dafür `scala.concurrent.Future` (startet sofort bei Erzeugung,
komponiert über Callbacks). Daneben haben sich von der Standardbibliothek
unabhängige Bibliotheken etabliert: Cats Effect `IO` (beschreibt einen
Ablauf zunächst nur als Wert, mit Ressourcen-Garantien über
`Resource`/`bracket`, aber wie Future auf verschachtelte
Monad-Transformer angewiesen, sobald mehrere Effekte kombiniert werden
sollen) und Kyo -- eine jüngere Bibliothek, die seit 2025 auf dem Weg zur
ersten stabilen Version ist (aktuell als Release Candidate, siehe unten)
@kyo_readme. Kyo tritt laut eigener Dokumentation an, genau dieses
Monad-Transformer-Problem über einen einzigen, generischen Mechanismus zu
lösen (algebraische Effekte, Infix-Typ `A < S`): ein Mechanismus für
beliebige Effekte statt wachsender Transformer-Stapel, der neue Effekte
einfacher kombinierbar machen und mit *weniger Boilerplate* als Cats
Effect auskommen soll @kyo_readme.

Dieses Versprechen ist bislang jedoch ausschließlich durch Kyo
selbst belegt und nicht unabhängig geprüft worden. Eine Stichprobe zeichnet
sogar ein gemischtes Bild: Bei einer bereits veröffentlichten, strukturell
ähnlichen Vergleichsserie @virtuslab2026_teil3 zeigt sich, dass die
dortige Kyo-Implementierung eines identischen Vergleichsbeispiels mit 69
Code-Zeilen die _längste_ von sechs Implementierungen ist und in einer
komplexeren Variante mit 50 Zeilen im Mittelfeld liegt (Rang~5 von~7) -- in
keiner der beiden Varianten also die kürzeste Implementierung @virtuslab_cloc_analysis.

Diese unsichere, teils widersprüchliche Befundlage macht die
Fragestellung dieser Arbeit relevant. Kyo ist noch jung: Es gibt bisher
nur Vorab-Versionen ("Release Candidates", aktuell RC7, Stand 21.10.2026)
und noch keine erste stabile 1.0-Version @kyo_readme. Entsprechend ist Kyo
in der Praxis deutlich weniger verbreitet als Cats Effect: 821 gegenüber
2.245 GitHub-Sternen (Stand 21.10.2026) @kyo_readme
@cats_effect_github_repo.
Für Teams, die Cats Effect bereits einsetzen oder eine Effect-Bibliothek
neu wählen, ist deshalb relevant, ob Kyo das Monad-Transformer-Problem
tatsächlich besser löst als Cats Effect. Ein belastbarer Nachweis würde es
ihnen erlauben, sich bei dieser Wahl selbstbewusst für oder gegen Kyo zu
entscheiden.

== Hauptforschungsfrage

#quote(block: true)[
  _Wie unterscheiden sich Futures, Cats Effect und Kyo in Typsicherheit,
  Code-Umfang und Kombinierbarkeit von Effekten, gemessen an einer
  identisch implementierten Beispielanwendung in fünf Ausbaustufen?_
]

Die Hauptforschungsfrage ist nach dem PICO-Schema ausgerichtet und in
vier Bestandteile zerlegt:
+ *Population/Problem:* dieselbe Beispielanwendung, ausgebaut in fünf Stufen
+ *Intervention:* die verwendete Effect-Bibliothek (Futures / Cats Effect / Kyo)
+ *Comparison:* die drei Ansätze gegeneinander, mit Future als Nullpunkt ohne Cancellation
+ *Outcome:* Code-Umfang (Codezeilen), eine Fehlerklassen-Taxonomie (Typsicherheit)
  sowie eine Diff-/Boilerplate-Kennzahl (Kombinierbarkeit von Effekten), ergänzt um
  eine Cognitive-Dimensions-Rubrik als qualitative Triangulation

== Sub-Forschungsfragen

+ Wie groß ist der absolute Code-Umfang (Codezeilen, normalisiert via
  `scalafmt`/`cloc`) der drei Ansätze innerhalb jeder einzelnen
  Ausbaustufe, bei identischer Fachlogik?
+ Wie verteilen sich die Fehlerklassen einer vorab definierten Taxonomie
  (compile-time / runtime-mit-Typ-Hinweis / runtime-ohne-Hinweis) über
  Futures, Cats Effect und Kyo, und wie unterscheiden sich insbesondere
  Cats Effect und Kyo direkt voneinander, je Ausbaustufe?
+ Wie groß ist der zusätzliche Code-Umfang (Diff-/Boilerplate-Kennzahl),
  den Futures, Cats Effect und Kyo jeweils für den Übergang zwischen zwei
  aufeinanderfolgenden Ausbaustufen benötigen -- mit besonderem Augenmerk
  auf den Wechsel von Ausbaustufe~2 zu~3 (Fehlerbehandlung kombiniert mit
  Nebenläufigkeit) und dem Unterschied in benötigten
  Monad-Transformer-Schichten zwischen Cats Effect und Kyo?
+ Wie groß ist die Abweichung zwischen den in Sub-Frage~1 und~3
  gemessenen Werten und Kyos Behauptung, das Monad-Transformer-Problem mit
  weniger Boilerplate als Cats Effect zu lösen, und in welche Richtung
  geht sie -- bestätigt, relativiert oder widerlegt die Messung das
  Versprechen?
+ _(Nur falls die Zeit für die optionale Erweiterung reicht, siehe
  Hauptteil)_ Wie unterscheidet sich die Ressourcen-Leck-Rate über mehrere
  Wiederholungen eines harten Verbindungsabbruchs zwischen Cats Effect und
  Kyo?

== Vorgehen

Als Beispielanwendung wird ein HTTP-Dienst mit echter
Datenbankanbindung dreimal gebaut (Futures, Cats Effect, Kyo) und in
fünf Stufen erweitert: sequenzielle Komposition, Fehlerbehandlung,
parallele Ausführung, Timeout/Abbruch, Ressourcen-Management. Verglichen
wird über feste Metriken (Codezeilen, Fehlerklassen-Taxonomie, Diff-Kennzahl) plus
einer Cognitive-Dimensions-Rubrik als qualitativer Triangulation, mit einem
externen Review-Schritt vor der finalen Metrik-Erhebung als
Bias-Gegenmaßnahme. Details dazu, zum Stand der Forschung sowie zu
Zeitplan und Gliederung folgen im Hauptteil.

= Hauptteil

== Begriffe und Abgrenzung

/ `Future` (`scala.concurrent.Future`): startet sofort bei Erzeugung
  ("eager"), komponiert über Callbacks/`for`-Comprehensions. Kann von
  Natur aus nicht abgebrochen werden -- eine anerkannte, offen diskutierte
  Design-Lücke @virtuslab2026_teil1. Future dient in dieser Arbeit als
  Nullpunkt, ohne die fehlende Cancellation dabei zu bewerten -- so
  entsteht keine künstlich konstruierte Benachteiligung.
/ Cats Effect `IO`: beschreibt einen Ablauf zunächst nur als Wert (lazy),
  mit Ressourcen-Garantien über `Resource`/`bracket` -- eine Ressource
  wird auch bei Abbruch mitten im Ablauf zuverlässig freigegeben
  ("Resource Safety").
/ Kyo: löst laut eigener Dokumentation die Aufgabe, mehrere Effekte wie
  Fehlerbehandlung und Nebenläufigkeit zu kombinieren, über algebraische
  Effekte mit modularen Handlern statt über verschachtelte
  Monad-Transformer, exponiert über den kompakten Infix-Typ `A < S`
  @kyo_readme. Kyo soll laut eigenen Angaben dieselbe
  Resource-Safety-Garantie wie Cats Effect bieten -- über einen anderen
  Mechanismus und mit weniger Boilerplate.
/ Monad-Transformer-Problem: Zwei verschiedene Effekt-Arten (z.~B.
  Fehlerbehandlung und Nebenläufigkeit) sind in Scala jeweils eigene
  Monaden, die sich nicht direkt in einer gemeinsamen for-Comprehension
  verketten lassen -- nur über Zusatzkonstrukte (`EitherT`, `OptionT`),
  die beide Typen ineinander verschachteln -- akademisch beschrieben bei
  #cite(<kiselyov2013extensible>, form: "prose")#[.]
/ Cognitive Dimensions of Notations: Rahmenwerk nach
  #cite(<green_petre_1996>, form: "prose")#[,] um Ergonomie-Fragen
  (Codeumfang, Änderbarkeit, Kombinierbarkeit) anhand fester Dimensionen
  statt nach Eindruck zu bewerten; für APIs operationalisiert durch
  #cite(<clarke2005>, form: "prose", supplement: [S. 131f.]) mit zwölf Dimensionen.

== Stand der Forschung und Abgrenzung

Eine strukturell ähnliche, bereits veröffentlichte Vergleichsserie
existiert: VirtusLab, "Comparing effect systems in Scala" @virtuslab2026_teil1
@virtuslab2026_teil2 @virtuslab2026_teil3, implementiert einen parallelen
Web-Crawler in sechs Ansätzen (Futures, Cats Effect, ZIO, Kyo, Gears, Ox).
Die Arbeit grenzt sich in drei Punkten von dieser Serie ab. Erstens
implementiert die Serie von VirtusLab pro Ansatz eine fertige Anwendung auf einmal,
während diese Arbeit fünf inkrementelle Ausbaustufen nutzt, die isoliert
zeigen, an welchem einzelnen Merkmal sich die Ansätze unterscheiden.
Zweitens akzeptiert die Serie Kyos
Boilerplate-Behauptung unkritisch, ohne sie an irgendeiner Stelle mit
Zahlen zu belegen @virtuslab2026_teil3; diese Arbeit prüft sie strukturiert
mit eigenen Metriken, mit dem bereits vorliegenden, nachgeprüften
Gegenbeleg aus der eigenen `cloc`-Analyse als Ausgangspunkt
@virtuslab_cloc_analysis. Drittens vergleicht die Serie rein über Prosa,
ohne Scoring oder Kriterien-Tabelle; diese Arbeit nutzt ein festes
Bewertungsraster (Cognitive Dimensions) zusätzlich zu eigenen Metriken.
Die eigene Beispielanwendung ist bewusst kein Web-Crawler, sondern ein
HTTP-Dienst mit echter Datenbankanbindung und vermeidet damit die
inhaltliche Nähe zur bestehenden Serie.

*Methodische Legitimation:* #cite(<lux2021>, form: "prose", supplement: [S. 52])
stand in seiner formal begutachteten Bachelorarbeit vor demselben
Grundproblem: Eine Einzelperson baut und bewertet mehrere Sprachvarianten
derselben Anwendung selbst (dort: Rust, C, Java). Gelöst wurde das über
eine Kombination aus Code-Metriken und Laufzeit-Messung -- dieser
Methodik-Aufbau wird in dieser Arbeit übernommen.

== Untersuchungsansatz

*Beispielanwendung in fünf Ausbaustufen:* (1)~sequenzielle Komposition,
(2)~Fehlerbehandlung, (3)~parallele Ausführung, (4)~Timeout/Abbruch,
(5)~Ressourcen-Management -- jede Stufe wird einmal mit Futures, Cats Effect
und Kyo implementiert. Die Beispielanwendung ist ein kleiner HTTP-Dienst
mit echter Datenbankanbindung (z.~B. Bestellungen abrufen/anlegen) gegen
PostgreSQL, betrieben über Docker Compose mit gepinntem Image-Tag und
einem minimalen `orders`-Schema, das vor jedem Messlauf per
Migrationsskript zurückgesetzt wird. Der
Datenbankzugriff in Stufe~5 wird bewusst zweimal gemessen, um einen
Störfaktor auszuschließen: Kyos eigenes SQL-Modul ist deutlich
jünger und weniger erprobt als die für Cats Effect etablierten
Bibliotheken `doobie`/`skunk`. Ein gemessener Unterschied könnte an
der Reife der Datenbank-Anbindung liegen statt am Effect-System selbst. Die
erste Messung verwendet deshalb einen einfachen, über alle drei Ansätze
identischen Datenbankzugriff ohne Zusatzbibliotheken; die zweite Messung
verwendet zusätzlich, getrennt berichtet, die in der Praxis jeweils
verbreitete Datenbank-Anbindung, um auch den tatsächlich genutzten
Zugriffsweg realistisch abzubilden.
Sofern der zeitliche Rahmen das
zulässt, ist als mögliche und wertvolle Ergänzung zum Vergleich von Cats
Effect und Kyo zusätzlich ein Resource-Safety-Testfall geplant. Hierbei
soll untersucht werden, wie Cats Effect und Kyo mit einem harten,
kontrollierten Abbruch der Verbindung zwischen Anwendung und Datenbank
umgehen -- ausgelöst über Toxiproxy als TCP-Proxy.

*Pro Stufe und Ansatz erhoben:* Code-Zeilen, normalisiert via
`scalafmt`/`cloc`; eine vorab fixierte Fehlerklassen-Taxonomie (compile-time /
runtime-mit-Typ-Hinweis / runtime-ohne-Hinweis), die Typsicherheit konkret
zählbar macht, mit einer vorläufigen, nicht abschließenden Liste
erwarteter Fehlerkategorien aus der Domäne eines HTTP-Dienstes mit
Datenbankanbindung (Verbindungsabbruch, Serialisierungsfehler, nicht
gefundene Ressource, Nebenläufigkeitskonflikt, Timeout); eine
Diff-/Boilerplate-Kennzahl über alle vier
Ausbaustufenübergänge, die "Kombinierbarkeit von Effekten" messbar macht; sowie
eine Cognitive-Dimensions-Rubrik als strukturierte
Selbstbewertung, die die quantitativen Befunde qualitativ trianguliert.
Bewusst nicht verwendet wird die unangepasste zyklomatische Komplexität
(McCabe), weil ihre Standardformel für imperativen Code konzipiert ist
und sich nachweislich nicht für funktionalen Code eignet
@hakansson_badran_2016.

*Bias-Gegenmaßnahmen:* Drei Maßnahmen greifen vor der Implementierung bzw.
während der Auswertung. Erstens Pre-Registration-light: Kriterien,
Metriken und Taxonomie werden vor Implementierungsbeginn schriftlich
fixiert, ergänzt um eine Formatter-Normalisierung des Codes. Zweitens ein
externer Review-Schritt vor der finalen Metrik-Erhebung durch eine
unabhängige, Scala-erfahrene Person; das ist die stärkste Einzelmaßnahme
gegen Bewertungs-Bias, die sich in der Literatur finden ließ
@nanz_et_al_2013. Drittens ein eigener Abschnitt "Bedrohungen der
Validität" nach dem Construct/Internal/External/Conclusion-Schema von
#cite(<wohlin2012>, form: "prose")#[.] Ein nicht eliminierbarer
Rest-Zweifel bleibt dabei bestehen: Eine Person implementiert und
bewertet alle drei Varianten. Dieser Rest-Zweifel wird im
Validitäts-Abschnitt offen benannt.

== Risiken und Scope-Grenzen

/ Future bietet von Natur aus keine Cancellation an: Ausbaustufe~4 testet
  deshalb kein unfaires Szenario, sondern ein realistisches Analogon --
  Timeout plus Prüfung, was mit der Ressource passiert.
/ Kyo ist Vorab-Software mit möglichen API-Änderungen während der Bearbeitung: Release-Candidate-Stand, noch keine stabile 1.0-Version --
  Gegenmaßnahme ist ein fester Versions-Pin zu Bearbeitungsbeginn.
/ Kyos eigenes SQL-Modul ist noch jung und wenig erprobt: gegenüber den
  für Cats Effect etablierten Bibliotheken `doobie`/`skunk` -- Kernmetriken
  werden deshalb bewusst über einen einfachen, für alle drei Ansätze
  gleichen Datenbankzugriff erhoben (siehe Untersuchungsansatz).
/ Einzelne Testfälle sind über echtes Netzwerk/Datenbank nicht deterministisch reproduzierbar: am ehesten Stufe~2 (Fehlerbehandlung) und
  Stufe~4 (Timeout/Abbruch) betroffen, weil Timing und Reihenfolge
  realer Ereignisse zwischen Durchläufen variieren -- als Backup-Plan ist
  eine einfache, lokale Datei-/Stream-Verarbeitung vorgesehen (z.~B. eine
  CSV-Datei einlesen), eine dokumentierte Ausnahme, kein zweiter
  vollständiger Durchlauf.
/ Ein harter Verbindungsabbruch lässt sich im eigenen Testaufbau eventuell nicht zuverlässig auslösen: Für Cats Effect ist dieses
  Fehlerverhalten über mehrere Jahre von unabhängigen Projekten
  wiederholt reproduziert und als GitHub-Issues dokumentiert worden
  @cats_effect_461 @cats_effect_4489 @skunk_572 -- eine Reproduktion ist
  daher wahrscheinlich. Für Kyo liegt dagegen nur ein einzelnes,
  mittlerweile behobenes Issue vor @kyo_issue_1820, also schwächere,
  aber vorhandene Evidenz. Weitere Varianten (Timeout- oder
  Fork/Join-bedingter Abbruch, Backpressure) sind kaum bis gar nicht
  belegt und bleiben deshalb außen vor. Falls sich der Verbindungsabbruch
  nicht reproduzieren lässt, kann diese optionale Erweiterung verworfen
  werden. Reicht stattdessen nur die Zeit nicht, bleibt die Frage für künftige 
  Arbeiten offen, ob Kyos andere interne Architektur das bei Cats Effect historisch
  dokumentierte Resource-Safety-Problem vermeidet oder nur verzögert.

== Zeitplan mit Meilensteinen

Die Bearbeitungszeit für Bachelorarbeiten am Fachbereich~4 der HTW Berlin
beträgt zehn Wochen @htw_richtlinie_ai_2024. Die Wochenangaben sind
Schätzungen vor Bearbeitungsbeginn:

/ Wochen 1--2: Related-Work-Vertiefung abschließen; Fehlerklassen-Taxonomie und
  Cognitive-Dimensions-Rubrik vor Implementierungsbeginn schriftlich
  fixieren; technisches Setup (Docker Compose, Migrationsskript, Formatter-/Metrik-Tooling, Repo-Grundgerüst für alle drei Varianten);
  externe Review-Person anfragen und bestätigen.
/ Wochen 3--6: Implementierung der fünf Ausbaustufen in Futures, Cats
  Effect und Kyo (Stufe~5 inkl. beider Datenbankzugriffsvarianten),
  parallel dazu Grundlagen-, Stand-der-Forschung- und Methodik-Kapitel
  ausarbeiten.
/ Woche 5--6: Entscheidung, ob neben den Kernmetriken noch Zeit für den
  optionalen Resource-Safety-Testfall bleibt.
/ Woche 6--7: Falls Zeit bleibt: Toxiproxy-Setup und optionaler
  Resource-Safety-Testfall.
/ Woche 7: Externer Review-Schritt vor finaler Metrik-Erhebung.
/ Woche 8: Finale Metrik-Erhebung (inkl. Diff-Kennzahl über alle vier
  Ausbaustufenübergänge), Prüfung der Kyo-Boilerplate-Behauptung.
/ Wochen 9--10: Verbleibende Kapitel (Implementierung, Auswertung,
  Diskussion, Fazit/Ausblick) ausarbeiten, Validitäts-/Grenzen-Abschnitt,
  Gesamtredaktion.

== Vorläufige Gliederung der Bachelorarbeit

+ *Einleitung:* Motivation, Forschungsfrage, Aufbau der Arbeit
+ *Grundlagen:* Futures, Cats Effect, Kyo; algebraische Effekte;
  Monad-Transformer-Problem; Cognitive Dimensions of Notations
+ *Stand der Forschung und Abgrenzung:* VirtusLab-Serie, akademische
  Effektsystem-Literatur
+ *Methodik:* Ausbaustufen-Design, Metriken, Fehlerklassen-Taxonomie,
  Bias-Gegenmaßnahmen, externer Review-Schritt
+ *Implementierung der Beispielanwendung:* drei Varianten, fünf
  Ausbaustufen
+ *Auswertung:* Codeumfang, Fehlerklassen/Typsicherheit,
  Cognitive-Dimensions-Rubrik, Prüfung der Kyo-Boilerplate-Behauptung
+ *Diskussion:* Bedrohungen der Validität, Grenzen
+ *Fazit und Ausblick*

= Schluss

== Erwarteter Beitrag

Die Arbeit liefert in erster Linie einen Beitrag zur Einordnung einer
konkreten Praxisentscheidung: eine strukturierte, selbst gemessene
Grundlage für genau die drei Dimensionen, die laut Kyo-Dokumentation den
Unterschied ausmachen sollen -- Typsicherheit, Code-Umfang und
Kombinierbarkeit von Effekten -- kurz vor Kyos erster stabiler Version.

Darüber hinaus liegt ein methodischer Eigenbeitrag vor, der über die
praktische Entscheidungshilfe hinausgeht, in drei Punkten. Erstens die
inkrementelle Ausbaustufen-Methodik, die isoliert zeigt, an welchem
einzelnen Merkmal sich die drei Ansätze konkret unterscheiden -- eine
Lücke, die die bestehende VirtusLab-Vergleichsserie nicht schließt.
Code-Umfang und Fehlerklassen sind dabei als Metrik-Konzepte selbst
etabliert, neu ist ihre Anwendung auf isolierte Ausbaustufen. Zweitens die
strukturierte, metrikgestützte Prüfung von Kyos eigener
Boilerplate-Behauptung, mit dem im Abschnitt Stand der Forschung
dargelegten, selbst nachgeprüften Gegenbeleg aus der eigenen
`cloc`-Analyse (@virtuslab_cloc_analysis) als Ausgangspunkt. Drittens die
Übertragung eines etablierten Bewertungsrahmens (Cognitive Dimensions of
Notations) auf einen Drei-Wege-Vergleich von Scala-Effect-Systemen,
kombiniert mit einem expliziten, literaturgestützten Vorgehen gegen
Bewertungs-Bias.

Als konkretes Artefakt entstehen dabei die drei vollständig implementierten
Ausbaustufen-Varianten (Futures, Cats Effect, Kyo) als Code-Repository sowie
der erhobene Metrik-Datensatz (Code-Umfang, Fehlerklassen-Zuordnung,
Diff-Kennzahl, Cognitive-Dimensions-Bewertung).

== Nutzen

Teams, die während Kyos Release-Candidate-Phase vor der Entscheidung
stehen, ob ein Umstieg oder Neueinsatz gegenüber dem etablierten Cats
Effect lohnt, erhalten statt Kyos eigenen, bislang unabhängig ungeprüften
Angaben konkrete, selbst gemessene Zahlen: wie viel zusätzlicher
Code-Umfang bei kombinierten Effekten tatsächlich anfällt und welche
Fehlerklassen zur Compile-Zeit abgefangen werden. Das Ergebnis ist eine
Entscheidungsgrundlage für diese konkrete, zeitlich begrenzte Situation,
keine allgemeine Prognose über eine Marktverschiebung zwischen
Scala-Effect-Systemen.

== Ausblick

Zwei Erweiterungen liegen bewusst außerhalb des Scopes dieser Arbeit: ein
Drei-Wege-Vergleich unter zusätzlichem Einbezug von ZIO sowie ein
lastgenerator-gestützter Performance-Vergleich. Da die Ergebnisse auf
Kyos Release-Candidate-Stand beruhen, wäre eine Wiederholung nach
Erreichen der stabilen 1.0-Version ein naheliegendes Follow-up. Ebenso
naheliegend wäre eine erneute Messung des Datenbankzugriffs in Stufe~5,
sobald Kyos eigenes SQL-Modul ausgereifter ist. Den im Validitäts-Abschnitt benannten
Rest-Zweifel (eine Person implementiert und bewertet alle drei Varianten)
könnte eine Praxisvalidierung an echten, bereits migrierten
Produktionscodebasen absichern, bewertet von mehreren unabhängigen
Entwickler:innen statt nur einer Person.

#bibliography("expose.bib", style: "ieee", title: "Literaturverzeichnis")
