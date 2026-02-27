from datetime import datetime, timezone

from fastapi.testclient import TestClient

from app.main import app
from app.models import FeedItem

client = TestClient(app)


def test_health_and_feed_today_shape(monkeypatch) -> None:
    health_resp = client.get("/health")
    assert health_resp.status_code == 200
    assert health_resp.json() == {"ok": True}

    mock_items = [
        FeedItem(
            title="AI headline",
            url="https://example.com/1",
            source="Example",
            published_at=datetime(2026, 2, 27, 10, 0, tzinfo=timezone.utc),
            summary="summary",
        )
    ]
    monkeypatch.setattr("app.api.feed.load_today_feed", lambda limit: mock_items[:limit])

    response = client.get("/feed/today?limit=10")
    assert response.status_code == 200
    payload = response.json()
    assert payload["count"] == 1
    assert isinstance(payload["items"], list)
    assert payload["items"][0]["title"] == "AI headline"
    assert payload["items"][0]["url"] == "https://example.com/1"
