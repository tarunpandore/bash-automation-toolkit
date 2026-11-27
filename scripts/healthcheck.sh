#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<EOF
Usage: $(basename "$0") [--url URL] [--expect CODE] [--webhook URL]
Checks HTTP health endpoint and optionally sends a JSON alert on failure.
EOF
}

URL="http://127.0.0.1:8080/health"
EXPECT="200"
WEBHOOK=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --url) URL="${2:?missing url}"; shift 2 ;;
    --expect) EXPECT="${2:?missing code}"; shift 2 ;;
    --webhook) WEBHOOK="${2:?missing webhook}"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage; exit 1 ;;
  esac
done

CODE="$(curl -s -o /dev/null -w "%{http_code}" --max-time 5 "$URL" || true)"
if [[ "$CODE" != "$EXPECT" ]]; then
  MSG="$(date -u -Is) DOWN url=${URL} status=${CODE} expected=${EXPECT}"
  echo "$MSG" >&2
  if [[ -n "$WEBHOOK" ]]; then
    curl -s -X POST -H "Content-Type: application/json" -d "{\"text\":\"${MSG}\"}" "$WEBHOOK" >/dev/null || true
  fi
  exit 1
fi

echo "$(date -u -Is) OK url=${URL} status=${CODE}"
