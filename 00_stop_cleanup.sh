#!/usr/bin/env bash
# Stop and remove previous ilumico / tunnel services (keeps your data folder)
set -euo pipefail

echo "==> Stopping old services"
for s in ilumico-tunnel ilumico-ngrok ilumico cloudflared; do
  if systemctl list-unit-files 2>/dev/null | grep -q "^${s}\.service"; then
    sudo systemctl stop "$s" 2>/dev/null || true
    sudo systemctl disable "$s" 2>/dev/null || true
  fi
done

echo "==> Removing old systemd unit files"
sudo rm -f /etc/systemd/system/ilumico.service
sudo rm -f /etc/systemd/system/ilumico-tunnel.service
sudo rm -f /etc/systemd/system/ilumico-ngrok.service
sudo rm -f /etc/systemd/system/cloudflared.service
sudo systemctl daemon-reload
sudo systemctl reset-failed 2>/dev/null || true

echo "==> Killing leftover manual processes"
pkill -f "gunicorn wsgi:app" 2>/dev/null || true
pkill -f "cloudflared tunnel --url" 2>/dev/null || true
pkill -f "ngrok http" 2>/dev/null || true

echo
echo "Old services removed."
echo "Data kept at: ~/ilumico/data (if it existed)"
echo "Next:"
echo "  bash ~/Desktop/ilumico_mint_deploy1/scripts/01_install.sh"
