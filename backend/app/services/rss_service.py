from __future__ import annotations

from datetime import datetime, timezone
from hashlib import sha1
from time import struct_time

import feedparser

from app.models import NewsItem

RSS_FEEDS: list[tuple[str, str]] = [
    (
        "Google News AI (US)",
        "https://news.google.com/rss/search"
        "?q=artificial+intelligence+when:1d"
        "&hl=en-US&gl=US&ceid=US:en",
    )
]


class RSSFetchError(RuntimeError):
    pass


def _to_datetime_utc(raw_time: struct_time | None) -> datetime:
    if raw_time is None:
        return datetime.now(timezone.utc)
    return datetime(*raw_time[:6], tzinfo=timezone.utc)


def _entry_to_news_item(entry: feedparser.FeedParserDict, source_name: str) -> NewsItem:
    link = entry.get("link", "")
    published_at = _to_datetime_utc(entry.get("published_parsed"))
    stable_id = sha1(link.encode("utf-8")).hexdigest()[:16]
    summary = entry.get("summary", "")
    return NewsItem(
        id=stable_id,
        title=entry.get("title", "Untitled"),
        link=link,
        summary=summary,
        source=entry.get("source", {}).get("title", source_name),
        published_at=published_at,
    )


def load_today_news(limit: int = 30) -> list[NewsItem]:
    today_local = datetime.now().astimezone().date()
    items: list[NewsItem] = []

    for source_name, feed_url in RSS_FEEDS:
        parsed = feedparser.parse(feed_url)
        if parsed.bozo and not parsed.entries:
            raise RSSFetchError(f"Failed to parse RSS feed: {feed_url}")

        for entry in parsed.entries:
            item = _entry_to_news_item(entry, source_name)
            if item.published_at.astimezone().date() == today_local:
                items.append(item)

    unique_by_id: dict[str, NewsItem] = {item.id: item for item in items}
    deduped = list(unique_by_id.values())
    deduped.sort(key=lambda x: x.published_at, reverse=True)
    return deduped[:limit]
