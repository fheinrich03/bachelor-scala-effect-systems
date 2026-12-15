@main
def main(): Unit =
  // countFiles()
  // helloWorld()
  // runBasics()

  val greeter = new Greeter("felix", "heinrich")
  greeter.greet()

  val point = Point(1, 2)
  val anotherPoint = Point(1, 2)
  val yetAnotherPoint = Point(2, 2)

  println("equals point 1&2: " + (point == anotherPoint))
  println("equals point 2&3: " + (anotherPoint == yetAnotherPoint))
