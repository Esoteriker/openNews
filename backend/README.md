# Backend (FastAPI MVP)

## Requirements
- Python 3.11+

## Start
```bash
python -m venv .venv && source .venv/bin/activate && pip install -r requirements.txt
uvicorn app.main:app --reload
```

## API
- `GET /health` -> `{ "ok": true }`
- `GET /feed/today?limit=10`

## OpenAPI docs
- Swagger UI: http://127.0.0.1:8000/docs
- ReDoc: http://127.0.0.1:8000/redoc

## Tests
```bash
pytest -q
```

## Daily digest job
```bash
python -m app.jobs.daily_digest
```

This command pulls today's feed, prints a short digest (top 5 titles + source),
and writes it to `backend/data/digests/YYYY-MM-DD.txt`.

## Secrets (for future real APIs)
- Use `backend/.env` for local secrets (copy from `backend/.env.example`).
- Do not commit real keys/tokens to git.
- `backend/.env*` is ignored by `.gitignore`.
