from dataclasses import dataclass


@dataclass(frozen=True)
class RSSSource:
    name: str
    url: str


RSS_TIMEOUT_SECONDS = 8.0

# Keep sources editable in one place for quick iteration.
RSS_SOURCES: list[RSSSource] = [
    RSSSource("OpenAI News", "https://openai.com/news/rss.xml"),
    RSSSource("Anthropic News", "https://www.anthropic.com/news/rss.xml"),
    RSSSource("Google Blog AI", "https://blog.google/technology/ai/rss/"),
    RSSSource("DeepMind Blog", "https://deepmind.google/discover/blog/rss.xml"),
    RSSSource("TechCrunch AI", "https://techcrunch.com/tag/artificial-intelligence/feed/"),
    RSSSource("VentureBeat AI", "https://venturebeat.com/category/ai/feed/"),
    RSSSource(
        "MIT Tech Review AI",
        "https://www.technologyreview.com/topic/artificial-intelligence/feed",
    ),
    RSSSource("The Verge AI", "https://www.theverge.com/rss/ai-artificial-intelligence/index.xml"),
]
