#!/usr/bin/env bash
# Start website manually (for a quick test)
set -euo pipefail

HOME_APP="$HOME/ilumico"
cd "$HOME_APP/app"
# shellcheck disable=SC1091
source .venv/bin/activate
set -a
# shellcheck disable=SC1091
source "$HOME_APP/.env"
set +a

echo "Starting: http://127.0.0.1:8080"
echo "LAN: http://$(hostname -I | awk '{print $1}'):8080"
echo "Ctrl+C to stop"
echo

exec gunicorn wsgi:app \
  --bind 0.0.0.0:${PORT:-8080} \
  --workers 1 \
  --threads 4 \
  --timeout 120
