#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<EOF
Usage: $(basename "$0") [--user USERNAME]
Idempotently provisions an Ubuntu host: creates non-root user, directories, and UFW rules.
EOF
}

APP_USER="deploy"
while [[ $# -gt 0 ]]; do
  case "$1" in
    -u|--user) APP_USER="${2:?missing user}"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage; exit 1 ;;
  esac
done

if command -v apt-get >/dev/null 2>&1 && [[ "$(id -u)" -eq 0 ]]; then
  export DEBIAN_FRONTEND=noninteractive
  apt-get update -qq
  apt-get install -y -qq curl ufw >/dev/null
fi

if ! id "$APP_USER" >/dev/null 2>&1; then
  useradd -m -s /bin/bash "$APP_USER"
fi

mkdir -p /opt/apps /var/log/apps
chown -R "${APP_USER}:${APP_USER}" /opt/apps /var/log/apps

if command -v ufw >/dev/null 2>&1 && [[ -d /run/systemd/system ]]; then
  ufw default deny incoming
  ufw default allow outgoing
  ufw allow 22/tcp
  ufw allow 80/tcp
  ufw allow 443/tcp
  ufw --force enable
fi

echo "Bootstrap complete (user=${APP_USER})."
