Futures vs. Cats Effect vs. Kyo

-> Typsicherheit, Boilerplate und kombinierbarkiet von Effekten


### Scala.concurrent.Future
- Komposition über Callbacks
- startet Sofort bei Erzeugung

### Cats Effect
- beschreibt einen Ablauf zunächst nur als Wert, mit Ressourcen-Garantien über Resource/bracket

### Kyo

- löst dieselbe Aufgabe über einen einzigen, generischen Mechanismus (algebraische Effekte, Infix-Typ A < S) löst, statt über verschachtelte Monad-Transformer [1]

---

## Functionale Programmierung 

1. [Functional Programming in 40 Minutes • Russ Olsen • GOTO 2024](https://www.youtube.com/watch?v=QujM1S3tP-I&t=1754s)
2. [Functional programming - A general introduction](https://www.youtube.com/watch?v=8z_bUIl_uPo)

- basiert auf Algebra - Mathematische Formeln
- Besteht aus einer Komposition von Funktionen (Abbildungen einer Menge auf eine andere)


@note für mich scheint es als wenn Kyo die ehrlichste Methode ist die dem Prinzip von Funktionaler Programmierung am treuesten bleibt