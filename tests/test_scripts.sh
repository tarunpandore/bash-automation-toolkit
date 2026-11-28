#!/usr/bin/env bash
set -euo pipefail

echo "=== 1. Help flags ==="
for s in scripts/*.sh; do
  bash "$s" --help >/dev/null
  echo "PASS: $s --help"
done

echo "=== 2. Log cleanup dry-run and delete ==="
TMP_LOGS="$(mktemp -d)"
trap 'rm -rf "$TMP_LOGS"' EXIT
touch -d "10 days ago" "${TMP_LOGS}/old.log"
touch "${TMP_LOGS}/fresh.log"

DRY_OUT="$(bash scripts/cleanup_logs.sh --dir "$TMP_LOGS" --days 7 --dry-run)"
echo "$DRY_OUT" | grep -q "old.log"
[[ -f "${TMP_LOGS}/old.log" ]]
echo "PASS: --dry-run kept old.log"

bash scripts/cleanup_logs.sh --dir "$TMP_LOGS" --days 7 >/dev/null
[[ ! -f "${TMP_LOGS}/old.log" && -f "${TMP_LOGS}/fresh.log" ]]
echo "PASS: cleanup deleted old.log and kept fresh.log"

echo "=== 3. Healthcheck failure exit code ==="
if bash scripts/healthcheck.sh --url "http://127.0.0.1:59999/health" 2>/dev/null; then
  echo "FAIL: expected non-zero exit code for unreachable port"
  exit 1
fi
echo "PASS: healthcheck returned non-zero on unreachable endpoint"

echo "=== 4. Idempotent bootstrap (twice safely) ==="
bash scripts/bootstrap_server.sh --user deploy
bash scripts/bootstrap_server.sh --user deploy
echo "PASS: bootstrap ran twice cleanly"
