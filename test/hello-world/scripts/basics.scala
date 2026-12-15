def runBasics(): Unit = {
  val x = 1
  println(x)

  println({
    var y = 2
    y + 1
  })

  val addOne = (x: Int) => x + 1
  println(addOne(1)) // 2
}



