from datetime import datetime

from pydantic import BaseModel, Field


class NewsItem(BaseModel):
    id: str
    title: str
    link: str
    summary: str = ""
    source: str = ""
    published_at: datetime = Field(description="ISO8601 datetime")


class NewsListResponse(BaseModel):
    date: str
    count: int
    items: list[NewsItem]
