# Typed vs. Untyped Languages (Cardelli)

Quelle: Cardelli, L. (2004): Type Systems. In: Computer Science Handbook, 2. Aufl. (`cardelli2004` in `thesis/references.bib`).
Seitenzahlen = PDF (`src/lucacardelli-typesystems.pdf`). Begriffe im Glossar: `thesis/glossary.typ`.

## Fehlerarten

- **Trapped Error:** Der Fehler hält das Programm von selbst sofort an und fällt dadurch auf (z. B. Division durch null).
- **Untrapped Error:** Der Fehler hält das Programm nicht an. Es läuft mit kaputten Daten weiter,
  und der Fehler zeigt sich später oder nie (z. B. Lesen hinter dem Array-Ende in C).
- **Forbidden Error:** Die Sprache verspricht, dass dieser Fehler nie auftritt. Dazu lehnt sie das Programm beim Kompilieren ab
  oder prüft vorher und hält kontrolliert an. Ein verhinderter Untrapped Error wird so zu einem Trapped Error
  (Java: `ArrayIndexOutOfBoundsException`). Forbidden Errors sollen alle Untrapped Errors und einen Teil der Trapped Errors umfassen (S. 3).
  Die Trapped Errors, die nicht forbidden sind, muss der Entwickler selbst vermeiden (S. 3).

### Woher die Namen kommen (eigene Erklärung, nicht bei Cardelli)

„Trap“ kommt vom Prozessor: Kann die CPU eine Operation nicht ausführen, löst sie eine Trap aus.
Die Begriffe beschreiben also, was eine Operation tut, wenn niemand eingreift, nicht, was die Sprache daraus macht.

- **Trapped:** Die Operation hält von selbst an, weil die CPU sie nicht ausführen kann. Der Fehler fällt also auf.
- **Untrapped:** Die Operation läuft einfach durch, weil die CPU sie ausführen kann. Ein Lesezugriff hinter das Array-Ende
  liest fremden Speicher, und die Maschine merkt nichts.

Vereinfachung: Nicht jeder Trapped Error ist eine CPU-Trap. Javas Exceptions kommen meist aus Prüfungen der JVM, nicht vom Prozessor.
Das Bild passt aber zur Grundidee: Fällt der Fehler von selbst auf oder nicht?

## Eigenschaften: Programm vs. Sprache

| Begriff | Bedeutung | Bezieht sich auf |
| --- | --- | --- |
| Safe | Es treten keine Untrapped Errors auf. | Programmteil; *Safe Language*, wenn das für alle Programme gilt |
| Well behaved | Es treten keine Forbidden Errors auf. | Programmteil |
| Strongly checked | Alle zulässigen Programme sind well behaved. | Sprache |
| Weakly checked | Statisch geprüft, aber nicht safe (z. B. C). | Sprache |

**Programmteil** = Cardellis *program fragment*: irgendein Stück Code, also ein Ausdruck, eine Funktion oder ein ganzes Programm.
*Safe* und *well behaved* sind Eigenschaften eines **konkreten** Programms. Die Frage ist: Kann dieser Code bei irgendeinem Lauf
einen Untrapped bzw. Forbidden Error auslösen?

**Ein Programm kann safe sein und ein anderes nicht**, zumindest in einer unsicheren Sprache wie C:

```c
int a[3];
a[1] = 5;   // dieses Programm: safe
a[7] = 5;   // dieses Programm: unsafe (schreibt in fremden Speicher)
```

Beide sind gültiges C. Ob ein Programm safe ist, hängt dort vom Code ab, also davon, was der Entwickler schreibt.

**Die Sprache bekommt die Eigenschaft, wenn sie für alle Programme gilt:**

- **Safe Language:** Jedes Programm ist safe. In Java gibt es kein `a[7]`, das fremden Speicher beschreibt.
  Man kann kein unsafe Programm schreiben, weil die Sprache es verhindert.
- **Strongly Checked Language:** Jedes **zulässige** Programm ist well behaved.
  Man kann also kein unsafe Programm schreiben, und auch Forbidden Trapped Errors wie `not(3)` kommen nicht vor.

**„Zulässig“ = die Sprache nimmt das Programm an:**

- **statisch geprüft** (Java, Scala): was der Compiler annimmt, also jedes well typed Programm. Ill typed Programme laufen nicht und zählen nicht.
- **dynamisch geprüft** (LISP): kein Typechecker, also jedes syntaktisch korrekte Programm.
  Die Prüfungen zur Runtime sorgen dafür, dass trotzdem kein Forbidden Error auftritt.

**Ausnahmen in der Praxis:** Manche sichere Sprachen erlauben unsicheren Code bewusst, aber nur abgegrenzt.
Modula-3 erlaubt unsichere Features nur in Modulen, die ausdrücklich als unsafe markiert sind (S. 4).

## Typed Language: immer statisch geprüft, die Prüfung zur Runtime kommt dazu

- Typed heißt bei Cardelli, dass es ein (statisches) Type System gibt, und das prüft der Typechecker zur Compile-Time.
  Er schreibt: „Typed languages can enforce good behavior … by performing static (i.e., compile time) checks …
  These languages are statically checked“ (PDF S. 3).
- Dazu kommt fast immer eine Prüfung zur Runtime: „Typed languages may also use a mixture of run time and static checks“ (S. 3).
  Ein Beispiel sind Array-Grenzen, die auch in Java zur Runtime geprüft werden (S. 3f.).
  Theoretisch ist diese Prüfung optional, praktisch hat sie fast jede Sprache.

## Untyped Language: nie statisch geprüft, zur Runtime nur optional

- Ohne statische Prüfung gibt es nach seiner Definition kein Type System. Hätte die Sprache eine statische Prüfung, wäre sie typed.
- Ob zur Runtime geprüft wird, ist eine eigene Frage. LISP prüft zur Runtime und ist damit safe und sogar strongly checked (S. 3).
  Assembler prüft gar nicht und ist untyped und unsafe (S. 4).

## Tabelle 1 „Safety“ (PDF S. 4)

|        | Typed    | Untyped   |
| ------ | -------- | --------- |
| Safe   | ML, Java | LISP      |
| Unsafe | C        | Assembler |
