#!/usr/bin/env bash
# Autostart ngrok with a fixed free domain
set -euo pipefail

DOMAIN="${1:-}"
if [ -z "$DOMAIN" ]; then
  echo "Usage: bash $0 your-static-domain"
  echo "Example: bash $0 my-shop.ngrok-free.app"
  exit 1
fi
DOMAIN="${DOMAIN#https://}"
DOMAIN="${DOMAIN#http://}"
DOMAIN="${DOMAIN%/}"

if ! command -v ngrok >/dev/null 2>&1; then
  echo "Run scripts/07_setup_ngrok.sh first"
  exit 1
fi

HOME_APP="$HOME/ilumico"
USER_NAME="$(whoami)"
NGROK_BIN="$(command -v ngrok)"

sudo systemctl stop ilumico-tunnel 2>/dev/null || true
sudo systemctl disable ilumico-tunnel 2>/dev/null || true

ENV_FILE="$HOME_APP/.env"
mkdir -p "$HOME_APP"
if [ -f "$ENV_FILE" ] && grep -q '^ILUMICO_HTTPS=' "$ENV_FILE"; then
  sed -i 's/^ILUMICO_HTTPS=.*/ILUMICO_HTTPS=1/' "$ENV_FILE"
elif [ -f "$ENV_FILE" ]; then
  echo 'ILUMICO_HTTPS=1' >> "$ENV_FILE"
fi
sudo systemctl restart ilumico 2>/dev/null || true

sudo tee /etc/systemd/system/ilumico-ngrok.service >/dev/null <<EOF
[Unit]
Description=ilumico ngrok static domain
After=network-online.target ilumico.service
Wants=network-online.target
Requires=ilumico.service

[Service]
Type=simple
User=$USER_NAME
ExecStart=$NGROK_BIN http --url=$DOMAIN 127.0.0.1:8080
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF

sudo systemctl daemon-reload
sudo systemctl enable ilumico-ngrok
sudo systemctl restart ilumico-ngrok

echo "https://$DOMAIN" > "$HOME_APP/public_url.txt"
echo
echo "ngrok fixed URL enabled:"
echo "  https://$DOMAIN"
echo "Check: sudo systemctl status ilumico-ngrok --no-pager"
