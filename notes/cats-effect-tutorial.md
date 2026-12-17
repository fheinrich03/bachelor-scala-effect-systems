
## Basics

Ersetzt def main
`object HelloWorld extends IOApp.Simple {`

Definiert ein Effekt
A `<-` B
- A effect name
- B ist der effekt selbst
- A.get -> zugriff auf den wert

`IO.ref(0)` - Effekt: Variable erstellen die von merheren Fibers gleichzeitig erreichbar ist
`IO.sleep` - Sleep
