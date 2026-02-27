from fastapi import FastAPI

from app.api.news import router as news_router

app = FastAPI(
    title="OpenNews Backend",
    version="0.1.0",
    description="Fetches AI news from public RSS feeds and serves today's list.",
)


@app.get("/health", tags=["system"])
async def health() -> dict[str, str]:
    return {"status": "ok"}


app.include_router(news_router)
