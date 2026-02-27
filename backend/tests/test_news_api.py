from datetime import datetime, timezone

from fastapi.testclient import TestClient

from app.main import app
from app.models import NewsItem

client = TestClient(app)


MOCK_ITEMS = [
    NewsItem(
        id="abc123",
        title="AI headline",
        link="https://example.com/1",
        summary="summary",
        source="Example",
        published_at=datetime(2026, 2, 27, 10, 0, tzinfo=timezone.utc),
    )
]


def test_today_news_success(monkeypatch) -> None:
    monkeypatch.setattr("app.api.news.load_today_news", lambda limit: MOCK_ITEMS[:limit])

    response = client.get("/api/v1/news/today")
    assert response.status_code == 200
    data = response.json()
    assert data["count"] == 1
    assert data["items"][0]["id"] == "abc123"


def test_news_detail_success(monkeypatch) -> None:
    monkeypatch.setattr("app.api.news.load_today_news", lambda limit: MOCK_ITEMS)

    response = client.get("/api/v1/news/abc123")
    assert response.status_code == 200
    assert response.json()["title"] == "AI headline"


def test_news_detail_not_found(monkeypatch) -> None:
    monkeypatch.setattr("app.api.news.load_today_news", lambda limit: MOCK_ITEMS)

    response = client.get("/api/v1/news/not-exist")
    assert response.status_code == 404
