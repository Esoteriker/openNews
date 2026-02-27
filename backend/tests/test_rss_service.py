from datetime import datetime, timedelta, timezone

from app.config import RSSSource
from app.models import FeedItem
from app.services import rss_service


def test_parse_feed_content_extracts_fields() -> None:
    xml = b"""
    <rss version='2.0'>
      <channel>
        <item>
          <title>AI Update</title>
          <link>https://example.com/news?id=1&utm_source=rss</link>
          <pubDate>Fri, 27 Feb 2026 10:00:00 GMT</pubDate>
          <description>Summary text</description>
        </item>
      </channel>
    </rss>
    """

    items = rss_service.parse_feed_content(xml, source_name="Example Feed")

    assert len(items) == 1
    assert items[0].title == "AI Update"
    assert items[0].url == "https://example.com/news?id=1"
    assert items[0].source == "Example Feed"
    assert items[0].summary == "Summary text"
    assert items[0].published_at.tzinfo == timezone.utc


def test_load_today_feed_dedupes_and_sorts(monkeypatch) -> None:
    now = datetime.now(timezone.utc)

    sources = [
        RSSSource("A", "https://a.example/rss"),
        RSSSource("B", "https://b.example/rss"),
        RSSSource("C", "https://c.example/rss"),
    ]
    monkeypatch.setattr(rss_service, "RSS_SOURCES", sources)

    source_a_items = [
        FeedItem(
            title="Older",
            url="https://example.com/dup",
            source="A",
            published_at=now - timedelta(hours=2),
            summary=None,
        ),
        FeedItem(
            title="Newest",
            url="https://example.com/new",
            source="A",
            published_at=now - timedelta(minutes=10),
            summary=None,
        ),
    ]

    source_b_items = [
        FeedItem(
            title="Duplicate Newer",
            url="https://example.com/dup",
            source="B",
            published_at=now - timedelta(minutes=20),
            summary=None,
        )
    ]

    def fake_fetch(source: RSSSource):
        if source.name == "A":
            return source_a_items
        if source.name == "B":
            return source_b_items
        raise RuntimeError("source unavailable")

    monkeypatch.setattr(rss_service, "fetch_source_items", fake_fetch)

    result = rss_service.load_today_feed(limit=10)

    assert [item.url for item in result] == ["https://example.com/new", "https://example.com/dup"]
    assert result[1].title == "Duplicate Newer"
