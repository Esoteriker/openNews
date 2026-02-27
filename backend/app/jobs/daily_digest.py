from __future__ import annotations

from datetime import datetime
from pathlib import Path

from app.services.rss_service import load_today_feed

DIGEST_SIZE = 5


def build_digest_text() -> str:
    today = datetime.now().astimezone().date().isoformat()
    items = load_today_feed(limit=20)[:DIGEST_SIZE]

    lines = [f"Daily AI Digest - {today}", ""]
    if not items:
        lines.append("No feed items found for today.")
    else:
        for idx, item in enumerate(items, start=1):
            lines.append(f"{idx}. [{item.source}] {item.title}")

    return "\n".join(lines) + "\n"


def digest_output_path() -> Path:
    backend_root = Path(__file__).resolve().parents[2]
    digest_dir = backend_root / "data" / "digests"
    digest_dir.mkdir(parents=True, exist_ok=True)

    today = datetime.now().astimezone().date().isoformat()
    return digest_dir / f"{today}.txt"


def main() -> None:
    text = build_digest_text()
    output_file = digest_output_path()
    output_file.write_text(text, encoding="utf-8")

    print(text, end="")
    print(f"Saved digest: {output_file}")


if __name__ == "__main__":
    main()
