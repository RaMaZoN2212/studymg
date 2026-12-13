#!/usr/bin/env bash
# Install ngrok (free fixed domain)
set -euo pipefail

echo "==> Installing ngrok"
if ! command -v ngrok >/dev/null 2>&1; then
  curl -fsSL https://ngrok-agent.s3.amazonaws.com/ngrok.asc \
    | sudo tee /etc/apt/trusted.gpg.d/ngrok.asc >/dev/null
  echo "deb https://ngrok-agent.s3.amazonaws.com buster main" \
    | sudo tee /etc/apt/sources.list.d/ngrok.list >/dev/null
  sudo apt update
  sudo apt install -y ngrok
fi

ngrok version
echo
echo "Next:"
echo "1) Open https://dashboard.ngrok.com — create free account"
echo "2) Copy AuthToken"
echo "3) Claim a Free Static Domain"
echo "4) Run:"
echo "     ngrok config add-authtoken YOUR_TOKEN"
echo "5) Then:"
echo "     bash ~/Desktop/ilumico_mint_deploy1/scripts/08_make_ngrok_service.sh your-name.ngrok-free.app"
