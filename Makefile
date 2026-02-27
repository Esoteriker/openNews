.PHONY: dev install-hooks secrets-check backend-setup backend-run backend-test backend-format

dev:
	./scripts/dev.sh

install-hooks:
	./scripts/install-hooks.sh

secrets-check:
	./scripts/check-secrets.sh all

backend-setup:
	cd backend && python3 -m venv .venv && . .venv/bin/activate && pip install -r requirements.txt

backend-run:
	cd backend && . .venv/bin/activate && uvicorn app.main:app --reload --host 127.0.0.1 --port 8000

backend-test:
	cd backend && . .venv/bin/activate && pytest -q
