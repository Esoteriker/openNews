#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BACKEND_DIR="$ROOT_DIR/backend"

PYTHON_BIN="${PYTHON_BIN:-python3}"
HOST="${HOST:-127.0.0.1}"
PORT="${PORT:-8000}"
VENV_DIR="$BACKEND_DIR/.venv"

if ! command -v "$PYTHON_BIN" >/dev/null 2>&1; then
  echo "[dev] Error: $PYTHON_BIN not found. Please install Python 3.11+."
  exit 1
fi

if [ ! -d "$VENV_DIR" ]; then
  echo "[dev] Creating virtual environment at backend/.venv"
  "$PYTHON_BIN" -m venv "$VENV_DIR"
fi

# shellcheck disable=SC1091
source "$VENV_DIR/bin/activate"

if ! python -c "import fastapi, uvicorn, feedparser, httpx" >/dev/null 2>&1; then
  echo "[dev] Installing backend dependencies"
  pip install -r "$BACKEND_DIR/requirements.txt"
fi

echo "[dev] Backend directory: $BACKEND_DIR"
echo "[dev] API docs:      http://$HOST:$PORT/docs"
echo "[dev] Today feed:    http://$HOST:$PORT/feed/today?limit=20"
echo "[dev] Starting FastAPI with uvicorn..."

cd "$BACKEND_DIR"
export WATCHFILES_FORCE_POLLING="${WATCHFILES_FORCE_POLLING:-true}"

if [ "${UVICORN_RELOAD:-1}" = "1" ]; then
  if ! uvicorn app.main:app --reload --host "$HOST" --port "$PORT"; then
    echo "[dev] Reload mode failed, retrying without --reload."
    uvicorn app.main:app --host "$HOST" --port "$PORT"
  fi
else
  uvicorn app.main:app --host "$HOST" --port "$PORT"
fi
