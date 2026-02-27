from fastapi import APIRouter, Query

from app.models import FeedTodayResponse
from app.services.rss_service import load_today_feed

router = APIRouter(prefix="/feed", tags=["feed"])


@router.get("/today", response_model=FeedTodayResponse)
async def get_today_feed(limit: int = Query(default=10, ge=1, le=50)) -> FeedTodayResponse:
    items = load_today_feed(limit=limit)
    return FeedTodayResponse(count=len(items), items=items)
