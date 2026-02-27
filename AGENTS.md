# AGENTS.md

## Project goal
Local-first MVP: FastAPI backend aggregates AI news from RSS/public sources once per request (no scheduler yet), serves a "today" feed. SwiftUI app (iOS+iPadOS+Mac Catalyst) shows the feed and opens articles.

## Non-goals (for now)
- No App Store / TestFlight / signing automation
- No X (Twitter) official API integration
- No login / accounts
- No paid services

## Repo structure
- backend/  FastAPI app + tests
- app/      SwiftUI app (single target + Mac Catalyst)
- docs/     architecture notes

## Backend rules
- Python 3.11+
- Use FastAPI + pydantic v2
- Provide endpoints:
  - GET /health
  - GET /feed/today?limit=10
- Use a small set of RSS sources configurable in backend/app/config.py
- De-dupe by URL; normalize timestamps; return ISO8601
- Add basic tests for parsing + endpoint smoke test

## App rules
- SwiftUI + async/await
- Use NavigationSplitView for iPad/Mac, works on iPhone too
- Minimal UI: Today list, detail view with in-app web view (SafariViewController or WebKit)
- Graceful errors + pull to refresh
- Separate Networking/Models from Views

## Quality bar
- Keep it simple; document run steps in README
- No secrets committed
- Prefer small PR-sized changes; explain decisions
