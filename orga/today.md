
1. Mail an die externe Review-Person (vormittags, kurz)
- Kontext: Das ist eine der Maßnahmen gegen Bias aus deinem Exposé. Eine Scala-erfahrene Person prüft vor der finalen Messung, ob deine drei Varianten idiomatisch geschrieben sind.
- Zeitraum nennen: 25. bis 31.01.2027.
- Offen: Wen fragst du? Das musst du selbst entscheiden.

2. KI-Protokoll anlegen (15 Minuten)
- Kontext: Das KI-Verzeichnis ist laut HTW-Richtlinie Pflicht. Führst du es laufend, musst du es im Februar nicht rekonstruieren.
- Umsetzung: z. B. orga/ai-usage.md mit den Spalten Datum, Werkzeug, wofür, Teil der Arbeit.
- Rückwirkend nachtragen: Claude hat dir bisher bei Plan-Review, Notizen-Korrektur, Mail-Entwurf, Recherche zur Richtlinie und dem Wertesystem-Entwurf geholfen.

3. Wertesystem: Fehlerklassen-Taxonomie (vormittags, Hauptaufgabe)
- Kontext: Sie beantwortet Sub-Frage 2 (Typsicherheit). Sie kommt als nächster Abschnitt in method/evaluation-framework.md.
- Drei Klassen aus dem Exposé:
  - compile-time
  - runtime mit Typ-Hinweis
  - runtime ohne Hinweis
- Erwartete Fehler aus dem Exposé: Verbindungsabbruch, Serialisierungsfehler, nicht gefundene Ressource, Nebenläufigkeitskonflikt, Timeout.
- Zu klären: eine genaue Definition jeder Klasse und wie du einen Fehler auslöst und zuordnest.
- Wie gestern: eine Entscheidung nach der anderen.
- Bleibt offen: Ob Fehler getypt sein müssen, klärst du beim Termin mit dem Prof im Januar.

4. Rohtext: Monad-Transformer-Problem (30 bis 60 Minuten, gestern nicht geschafft)
- Wohin: thesis/02-fundamentals.typ.
- Geprüfte Quellen:
  - kiselyov2013extensible und bogard_boilerplate in src/expose/expose.bib
  - cats_eithert in thesis/candidates.bib
- Rohmaterial: der Abschnitt „Unterschiede Cats Effect vs. Kyo“ in notes/kyo-intro.md, dazu die Idee in thesis/01-introduction.typ.

5. Kyo-READMEs fertig lesen (nachmittags)
- kyo-prelude mit Abort und kyo-core mit Sync, Async und Scope, immer auf dem Tag v1.0.0-RC7. Die Links stehen in todo.md, Abschnitt 2.

6. Log in log/woche2.md.

Nebenbei offen:
- Antwort vom Prof: Schau in dein HTW-Postfach.
- Drei neue Quellen: Park, Nagappan & Ball und Nugroho sind noch nicht in candidates.bib.
- Git: Die 5 Commits von gestern sind noch nicht gepusht. Die heutigen Änderungen an todo.md und ai-context.md sind noch nicht committet.

---

Vorschlag für heute

1. Cardelli Abschnitt 1 lesen, etwa 30 Minuten.
2. Methodik-Teil von Gao et al. lesen, etwa 30 Minuten.
3. Abort im kyo-prelude-README lesen.
4. Danach entscheiden wir E1 und E2 zusammen, wie gestern eine nach der anderen. Am besten mit einem kleinen Test: dieselbe Funktion mit dem Fall „nicht gefunden“ in allen drei Varianten.

Soll ich in method/evaluation-framework.md einen Abschnitt für die Taxonomie anlegen, mit E1 bis E6 als offenen Punkten?