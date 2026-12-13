#!/usr/bin/env bash
# Autostart website with systemd
set -euo pipefail

HOME_APP="$HOME/ilumico"
USER_NAME="$(whoami)"
SERVICE_FILE="/etc/systemd/system/ilumico.service"

sudo tee "$SERVICE_FILE" >/dev/null <<EOF
[Unit]
Description=ilumico shop web
After=network.target

[Service]
Type=simple
User=$USER_NAME
WorkingDirectory=$HOME_APP/app
EnvironmentFile=$HOME_APP/.env
ExecStart=$HOME_APP/app/.venv/bin/gunicorn wsgi:app --bind 0.0.0.0:8080 --workers 1 --threads 4 --timeout 120
Restart=always
RestartSec=3

[Install]
WantedBy=multi-user.target
EOF

sudo systemctl daemon-reload
sudo systemctl enable ilumico
sudo systemctl restart ilumico
sudo systemctl status ilumico --no-pager

echo
echo "ilumico service enabled on boot."
echo "Open: http://127.0.0.1:8080"
