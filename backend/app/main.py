from fastapi import FastAPI

from app.api.feed import router as feed_router

app = FastAPI(
    title="OpenNews Backend",
    version="0.2.0",
    description="Aggregates AI news from RSS/public feeds and serves today's feed.",
)


@app.get("/health", tags=["system"])
async def health() -> dict[str, bool]:
    return {"ok": True}


app.include_router(feed_router)
