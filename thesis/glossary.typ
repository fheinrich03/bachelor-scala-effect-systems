// Glossar (optional laut Richtlinie Abschnitt 2.3, "bei Bedarf", mit den Gutachtern abstimmen).
// Fachbegriffe stehen im Text auf Englisch, ohne Übersetzung. Hier steht für jeden Begriff eine kurze deutsche Erklärung.
// Nur Begriffe aufnehmen, die im Text vorkommen oder voraussichtlich vorkommen werden. Neue Begriffe mit Quelle ergänzen, alphabetisch sortiert.
// Typsystem-Begriffe: sinngemäß nach Cardelli, "Defining Terms" (PDF S. 37f.), nicht wörtlich übersetzt.

#heading(numbering: none)[Glossar]

// "// @todo - original" = Definition steht noch wörtlich im englischen Original, sinngemäß auf Deutsch umschreiben.

Die Begriffe zu Typsystemen folgen @cardelli2004[S. 37f.], die Begriffe zu Scala der offiziellen Dokumentation.

/ Contravariant: A type that varies in the inverse direction from one of its parts with respect to subtyping. The main example is the contravariance of function types in their domain. // @todo - original
/ Covariant: A type that varies in the same direction as one of its parts with respect to subtyping. // @todo - original
/ Dynamic checking: Prüfungen zur Runtime, die verbotene Fehler (_forbidden errors_) erkennen und verhindern.
/ Dynamically checked language: A language where good behavior is enforced during execution. // @todo - original
/ Execution error: Fehler während der Ausführung eines Programms, z. B. ein Absturz oder unbemerkt beschädigte Daten.
/ Explicitly typed language: Typisierte Sprache, in der die Typen Teil der Syntax sind, also im Quelltext stehen.
/ Forbidden error: Ausführungsfehler aus einer vorab festgelegten Klasse, typischerweise eine Operation auf einem unpassenden Wert wie `not(3)`. Umfasst alle untrapped errors und einen Teil der trapped errors.
/ Higher-Kinded Type: Typkonstruktor wie `List` oder `Map`, der als Typparameter übergeben werden kann @scala3_ref_kind_polymorphism.
/ Ill typed: Ein Programmteil, der die Regeln des Typsystems nicht erfüllt. Er muss nicht fehlerhaft sein; der Typechecker kann gutes Verhalten nur nicht garantieren.
/ Implicitly typed language: Typisierte Sprache, in der die Typen nicht im Quelltext stehen müssen, sondern abgeleitet werden.
/ Intersection Type: Typ `A & B` für Werte, die zugleich vom Typ `A` und vom Typ `B` sind @scala3_book_intersection_types.
/ Polymorphism: The ability of a program fragment to have multiple types (opposite of monomorphism). // @todo - original
/ Safe language: Sprache, in der keine untrapped errors auftreten können.
/ Static checking: Prüfungen zur Compile-Time, im Wesentlichen das Typechecking.
/ Statically checked language: A language where good behavior is determined before execution. // @todo - original
/ Strongly checked language: Sprache, in der zur Runtime keine forbidden errors auftreten können.
/ Subsumption: A fundamental rule of subtyping, asserting that if a term has a type A, which is a subtype of a type B, then the term also has type B. // @todo - original
/ Subtyping: A reflexive and transitive binary relation over types that satisfies subsumption; it asserts the inclusion of collections of values. // @todo - original
/ Trapped error: Ausführungsfehler, der die Berechnung sofort beendet, z. B. eine Division durch null.
/ Type: Menge von Werten; eine obere Grenze der Werte, die ein Programmteil während der Ausführung annehmen kann.
/ Type Class: Trait mit Typparametern, der einem bestehenden Datentyp ohne Vererbung neues Verhalten gibt; Implementierungen als `given`-Instanzen @scala3_book_type_classes.
/ Type inference: Ableiten eines Typs für ein Programm innerhalb eines Typsystems.
/ Type rule: A component of a type system. A rule stating the conditions under which a particular program construct will not cause forbidden errors. // @todo - original
/ Type safety: Eigenschaft, dass Programme keine untrapped errors verursachen.
/ Type soundness: Eigenschaft, dass Programme keine forbidden errors verursachen.
/ Type system: Menge von Typregeln einer typisierten Sprache.
/ Typechecker: Teil eines Compilers oder Interpreters, der das Typechecking durchführt.
/ Typechecking: Prüfen eines Programms vor der Ausführung, ob es die Regeln des Typsystems erfüllt, um forbidden errors zu verhindern.
/ Typed language: Sprache mit einem (statischen) Typsystem, unabhängig davon, ob Typen im Quelltext stehen.
/ Typing error: An error reported by a typechecker to warn against possible execution errors. // @todo - original
/ Union Type: Typ `A | B` für Werte, die entweder vom Typ `A` oder vom Typ `B` sind @scala3_book_union_types.
/ Untrapped error: Ausführungsfehler, der die Berechnung nicht sofort beendet und eine Zeit lang unbemerkt bleibt.
/ Untyped language: Sprache ohne (statisches) Typsystem oder mit einem einzigen Typ, der alle Werte enthält.
/ Weakly checked language: A language that is statically checked but provides no clear guarantee of absence of execution errors. // @todo - original
/ Well behaved: Ein Programmteil, der zur Runtime keine forbidden errors verursacht.
/ Well typed: Ein Programmteil, der die Regeln des Typsystems erfüllt.
