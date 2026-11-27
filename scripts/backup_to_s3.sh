#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<EOF
Usage: $(basename "$0") --src DIR --bucket BUCKET [--endpoint-url URL]
Creates a timestamped tar.gz backup and uploads it to S3 (or LocalStack via --endpoint-url).
EOF
}

SRC=""
BUCKET=""
ENDPOINT_URL=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --src) SRC="${2:?missing src}"; shift 2 ;;
    --bucket) BUCKET="${2:?missing bucket}"; shift 2 ;;
    --endpoint-url) ENDPOINT_URL="${2:?missing endpoint}"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage; exit 1 ;;
  esac
done

if [[ -z "$SRC" || -z "$BUCKET" ]]; then
  usage >&2
  exit 1
fi

STAMP="$(date -u +%F-%H%M%S)"
ARCHIVE="/tmp/backup-${STAMP}.tar.gz"
trap 'rm -f "$ARCHIVE"' EXIT

tar -czf "$ARCHIVE" -C "$(dirname "$SRC")" "$(basename "$SRC")"

AWS_ARGS=(s3 cp "$ARCHIVE" "s3://${BUCKET}/$(hostname)/backup-${STAMP}.tar.gz")
if [[ -n "$ENDPOINT_URL" ]]; then
  AWS_ARGS=(--endpoint-url "$ENDPOINT_URL" "${AWS_ARGS[@]}")
fi

aws "${AWS_ARGS[@]}"
echo "Uploaded backup to s3://${BUCKET}/$(hostname)/backup-${STAMP}.tar.gz"
