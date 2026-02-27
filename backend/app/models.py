from datetime import datetime

from pydantic import BaseModel, Field


class FeedItem(BaseModel):
    title: str
    url: str
    source: str
    published_at: datetime = Field(description="ISO8601 timestamp in UTC")
    summary: str | None = None


class FeedTodayResponse(BaseModel):
    count: int
    items: list[FeedItem]
