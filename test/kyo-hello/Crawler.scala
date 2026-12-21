import kyo.*

object Crawler:
  def crawl = {
    val urls: Chunk[String] = Chunk("https://a.example", "https://b.example")
    Async.foreachDiscard(urls, concurrency = 8) { url =>
      fetch(url).map { status =>
        Log.warn(s"$url -> $status")
      }
    }
  }

  def fetch(url: String): Int < Async =
    Async.sleep(100.millis).andThen(200)
end Crawler
