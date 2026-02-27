from __future__ import annotations

from datetime import datetime, timezone
from email.utils import parsedate_to_datetime
from urllib.parse import parse_qsl, urlencode, urlsplit, urlunsplit

import feedparser
import httpx

from app.config import RSS_SOURCES, RSS_TIMEOUT_SECONDS, RSSSource
from app.models import FeedItem

_TRACKING_QUERY_KEYS = {"fbclid", "gclid", "mc_cid", "mc_eid"}


def normalize_url(raw_url: str) -> str:
    raw_url = raw_url.strip()
    if not raw_url:
        return ""

    parts = urlsplit(raw_url)
    query_items = [
        (key, value)
        for key, value in parse_qsl(parts.query, keep_blank_values=True)
        if key.lower() not in _TRACKING_QUERY_KEYS and not key.lower().startswith("utm_")
    ]
    query = urlencode(query_items)

    path = parts.path.rstrip("/")
    return urlunsplit((parts.scheme.lower(), parts.netloc.lower(), path, query, ""))


def _parse_datetime(entry: feedparser.FeedParserDict) -> datetime | None:
    for key in ("published_parsed", "updated_parsed", "created_parsed"):
        value = entry.get(key)
        if value is not None:
            return datetime(*value[:6], tzinfo=timezone.utc)

    for key in ("published", "updated", "created"):
        raw = entry.get(key)
        if not raw:
            continue

        try:
            parsed = parsedate_to_datetime(raw)
        except (TypeError, ValueError):
            parsed = None

        if parsed is None:
            try:
                parsed = datetime.fromisoformat(raw.replace("Z", "+00:00"))
            except ValueError:
                continue

        if parsed.tzinfo is None:
            parsed = parsed.replace(tzinfo=timezone.utc)
        return parsed.astimezone(timezone.utc)

    return None


def parse_feed_content(feed_content: bytes, source_name: str) -> list[FeedItem]:
    parsed = feedparser.parse(feed_content)
    items: list[FeedItem] = []

    for entry in parsed.entries:
        title = (entry.get("title") or "").strip()
        url = normalize_url((entry.get("link") or entry.get("id") or "").strip())
        published_at = _parse_datetime(entry)
        if not title or not url or published_at is None:
            continue

        summary = (entry.get("summary") or entry.get("description") or "").strip() or None
        items.append(
            FeedItem(
                title=title,
                url=url,
                source=source_name,
                published_at=published_at,
                summary=summary,
            )
        )

    return items


def fetch_source_items(source: RSSSource) -> list[FeedItem]:
    with httpx.Client(timeout=RSS_TIMEOUT_SECONDS, follow_redirects=True) as client:
        response = client.get(source.url)
        response.raise_for_status()

    return parse_feed_content(response.content, source_name=source.name)


def load_today_feed(limit: int = 10) -> list[FeedItem]:
    local_today = datetime.now().astimezone().date()
    all_items: list[FeedItem] = []

    for source in RSS_SOURCES:
        try:
            all_items.extend(fetch_source_items(source))
        except Exception:
            # Any single source can fail without breaking the response.
            continue

    today_items = [item for item in all_items if item.published_at.astimezone().date() == local_today]

    latest_by_url: dict[str, FeedItem] = {}
    for item in today_items:
        current = latest_by_url.get(item.url)
        if current is None or item.published_at > current.published_at:
            latest_by_url[item.url] = item

    sorted_items = sorted(latest_by_url.values(), key=lambda item: item.published_at, reverse=True)
    return sorted_items[:limit]
