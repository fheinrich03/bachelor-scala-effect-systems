// Hauptdatei der Arbeit: bindet die Kapitel ein. Kompilieren: typst compile thesis/main.typ
// Format (Vorlage, Ränder, Schrift, Zeilenabstand, Zitierstil) ist vorläufig: Richtlinie Abschnitt 2.4.2,
// mit dem Erstgutachter abstimmen (Mail vom 2026-12-21, Antwort offen). Deckblatt nach Anhang A der Richtlinie prüfen.

#let title = [Scala Effect-Systems im Vergleich]
#let subtitle = [Futures, Cats Effect und Kyo nach Typsicherheit, Code-Umfang und Kombinierbarkeit von Effekten]

#set document(title: title, author: "Felix Heinrich")
#set text(lang: "de", size: 11pt)
#set page(paper: "a4", margin: 2.5cm)
#set par(justify: true)
#set heading(numbering: "1.1")

#show heading.where(level: 1): it => {
  pagebreak(weak: true)
  it
}

// --- Deckblatt ---------------------------------------------------------------

#page(numbering: none)[
  #align(center)[
    #v(2cm)
    Hochschule für Technik und Wirtschaft Berlin \
    Fachbereich 4 · Angewandte Informatik (B.Sc.)
    #v(3cm)
    #text(size: 20pt, weight: "bold", title)
    #v(0.5cm)
    #text(size: 14pt, subtitle)
    #v(2cm)
    Bachelorarbeit
    #v(3cm)
    #table(
      columns: 2,
      stroke: none,
      align: (right, left),
      [Vorgelegt von:], [Felix Heinrich],
      [Matrikelnummer:], [593933],
      [Erstgutachter:], [Prof. Dr.-Ing. Hendrik Gärtner],
      [Zweitgutachter:], [Prof. Dr. Christian Herta],
      [Abgabe:], [22.02.2027],
    )
  ]
]

// --- Verzeichnisse (römisch nummeriert) ---------------------------------------

#set page(numbering: "I")
#counter(page).update(1)

#outline()

// --- Text (arabisch nummeriert) ----------------------------------------------

#set page(numbering: "1")
#counter(page).update(1)

#include "01-introduction.typ"
#include "02-fundamentals.typ"
#include "03-related-work.typ"
#include "04-methodology.typ"
#include "05-implementation.typ"
#include "06-evaluation.typ"
#include "07-discussion.typ"
#include "08-conclusion.typ"

// --- Anhang ------------------------------------------------------------------

#bibliography("references.bib", title: "Literaturverzeichnis")

#include "glossary.typ"

// Pflichtteil laut Richtlinie Abschnitt 2.3: Eigenständigkeitserklärung und KI-Verzeichnis
// (Vorlage der HTW, Grundlage: orga/ai-usage.md). Folgt in Woche 10.
