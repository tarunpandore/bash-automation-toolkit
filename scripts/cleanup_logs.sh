#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<EOF
Usage: $(basename "$0") --dir DIR [--days N] [--dry-run]
Deletes *.log files older than N days (default: 7). Dry-run prints matches without deleting.
EOF
}

TARGET_DIR=""
DAYS=7
DRY_RUN=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dir) TARGET_DIR="${2:?missing dir}"; shift 2 ;;
    --days) DAYS="${2:?missing days}"; shift 2 ;;
    --dry-run) DRY_RUN=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage; exit 1 ;;
  esac
done

if [[ -z "$TARGET_DIR" || ! -d "$TARGET_DIR" ]]; then
  echo "Invalid directory: ${TARGET_DIR:-unset}" >&2
  exit 1
fi

if [[ "$DRY_RUN" -eq 1 ]]; then
  find "$TARGET_DIR" -type f -name '*.log' -mtime "+${DAYS}" -print
else
  find "$TARGET_DIR" -type f -name '*.log' -mtime "+${DAYS}" -print -delete
fi
