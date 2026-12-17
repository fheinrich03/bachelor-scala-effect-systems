name := "kyo-tutorial"

scalaVersion := "3.10.1"

libraryDependencies ++= Seq(
  "io.getkyo" %% "kyo-core" % "1.0.0-RC7",
  "io.getkyo" %% "kyo-http" % "1.0.0-RC7" // optional: HTTP client/server
)

scalacOptions ++= Seq(
  "-Wvalue-discard",
  "-Wnonunit-statement",
  "-Wconf:msg=(unused.*value|discarded.*value|pure.*statement):error",
  "-language:strictEquality"
)
