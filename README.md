# bash-automation-toolkit

Idempotent Bash automation scripts for Ubuntu server provisioning, HTTP health checking, log retention cleanup, and S3-compatible backups—validated with `shellcheck` and automated tests in GitHub Actions.

## Scripts
- [`scripts/bootstrap_server.sh`](scripts/bootstrap_server.sh) — Idempotently installs dependencies, creates the `deploy` user, sets directory ownership, and configures `ufw` (safe to run multiple times).
- [`scripts/healthcheck.sh`](scripts/healthcheck.sh) — Checks an HTTP endpoint, logs UTC status, exits non-zero for `cron`/CI, and optionally posts to a webhook on failure.
- [`scripts/backup_to_s3.sh`](scripts/backup_to_s3.sh) — Archives a target folder with `tar`, cleans up `/tmp` via `trap`, and uploads to AWS S3 or LocalStack (`--endpoint-url`).
- [`scripts/cleanup_logs.sh`](scripts/cleanup_logs.sh) — Finds and deletes `*.log` files older than `N` days, with `--dry-run` safety by default.

## Usage
Every script supports `--help`:
```bash
bash scripts/bootstrap_server.sh --help
bash scripts/healthcheck.sh --url http://127.0.0.1:8080/health
bash scripts/cleanup_logs.sh --dir /var/log/apps --days 7 --dry-run
bash scripts/backup_to_s3.sh --src /opt/apps --bucket my-backups --endpoint-url http://localhost:4566
```

## Verification
```bash
shellcheck scripts/*.sh tests/*.sh
sudo bash tests/test_scripts.sh
```
Verified on `ubuntu:24.04` Docker and GitHub Actions `ubuntu-latest`.

## Cost & Teardown
- **Cost:** `$0` (uses local Ubuntu / Docker / LocalStack S3).
