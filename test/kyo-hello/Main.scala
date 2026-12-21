import kyo.*

object Main extends KyoApp:
  run {
    val hello = Hello
    val crawler = Crawler

    hello.greet.andThen(crawler.crawl)

  }
end Main
