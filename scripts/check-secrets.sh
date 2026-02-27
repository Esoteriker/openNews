#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MODE="${1:-staged}"

usage() {
  echo "Usage: $0 [staged|all]"
}

if [[ "$MODE" != "staged" && "$MODE" != "all" ]]; then
  usage
  exit 2
fi

cd "$ROOT_DIR"

# High-signal patterns only to reduce false positives.
PATTERN='(AKIA[0-9A-Z]{16}|ASIA[0-9A-Z]{16}|ghp_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,}|sk-[A-Za-z0-9]{20,}|BEGIN (RSA|OPENSSH|EC) PRIVATE KEY|xox[baprs]-[A-Za-z0-9-]{20,}|AIza[0-9A-Za-z\-_]{35}|(API|SECRET|ACCESS|PRIVATE|AUTH)_?(KEY|TOKEN)\s*[:=]\s*[A-Za-z0-9_\-\/\.]{12,}|PASSWORD\s*[:=]\s*[A-Za-z0-9_\-\/\.]{8,}|DATABASE_URL\s*=\s*\S+://\S+)'

collect_files() {
  if [[ "$MODE" == "all" ]]; then
    git ls-files
  else
    git diff --cached --name-only --diff-filter=ACMR
  fi
}

FILES=()
while IFS= read -r line; do
  [[ -n "$line" ]] || continue
  FILES+=("$line")
done < <(collect_files)

if [[ ${#FILES[@]} -eq 0 ]]; then
  echo "[secrets] No files to scan."
  exit 0
fi

if command -v gitleaks >/dev/null 2>&1 && [[ "$MODE" == "all" ]]; then
  echo "[secrets] Running gitleaks full scan..."
  if ! gitleaks detect --no-git --source "$ROOT_DIR" --redact --no-banner; then
    echo "[secrets] gitleaks found potential secrets."
    exit 1
  fi
  echo "[secrets] gitleaks passed."
  exit 0
fi

echo "[secrets] Running regex scan ($MODE)..."

found=0
for file in "${FILES[@]}"; do
  [[ -f "$file" ]] || continue

  # Skip generated binaries or known safe placeholder templates.
  case "$file" in
    *.png|*.jpg|*.jpeg|*.gif|*.pdf|*.xcassets/*|*.appiconset/*)
      continue
      ;;
    *.example)
      continue
      ;;
  esac

  if rg -n -I -H -e "$PATTERN" "$file" >/tmp/opennews-secrets-match.txt 2>/dev/null; then
    echo "[secrets] Potential secret in $file"
    cat /tmp/opennews-secrets-match.txt
    found=1
  fi
done

if [[ $found -eq 1 ]]; then
  echo "[secrets] Blocked: remove or move secrets to .env/.secrets manager before commit."
  exit 1
fi

echo "[secrets] Passed."
