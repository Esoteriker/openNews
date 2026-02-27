from datetime import date

from fastapi import APIRouter, HTTPException, Query

from app.models import NewsItem, NewsListResponse
from app.services.rss_service import RSSFetchError, load_today_news

router = APIRouter(prefix="/api/v1/news", tags=["news"])


@router.get("/today", response_model=NewsListResponse)
async def get_today_news(limit: int = Query(default=30, ge=1, le=100)) -> NewsListResponse:
    try:
        items = load_today_news(limit=limit)
    except RSSFetchError as exc:
        raise HTTPException(status_code=502, detail=str(exc)) from exc

    return NewsListResponse(date=date.today().isoformat(), count=len(items), items=items)


@router.get("/{news_id}", response_model=NewsItem)
async def get_news_detail(news_id: str) -> NewsItem:
    try:
        items = load_today_news(limit=100)
    except RSSFetchError as exc:
        raise HTTPException(status_code=502, detail=str(exc)) from exc

    for item in items:
        if item.id == news_id:
            return item

    raise HTTPException(status_code=404, detail="News item not found for today")
