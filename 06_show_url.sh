#!/usr/bin/env bash
# Show current free Cloudflare URL (may change after reboot)
set -euo pipefail

HOME_APP="$HOME/ilumico"
URL_FILE="$HOME_APP/public_url.txt"

echo "==> Service status"
systemctl is-active ilumico 2>/dev/null && echo "ilumico:        active" || echo "ilumico:        NOT running"
systemctl is-active ilumico-tunnel 2>/dev/null && echo "ilumico-tunnel: active" || echo "ilumico-tunnel: NOT running"
systemctl is-active ilumico-ngrok 2>/dev/null && echo "ilumico-ngrok:  active" || true
echo

URL=""
if [ -f "$URL_FILE" ]; then
  URL="$(tr -d '[:space:]' < "$URL_FILE")"
fi
if [ -z "$URL" ]; then
  URL="$(journalctl -u ilumico-tunnel -n 80 --no-pager 2>/dev/null \
    | grep -oE 'https://[a-zA-Z0-9.-]+\.trycloudflare\.com' \
    | tail -1 || true)"
fi
if [ -z "$URL" ] && [ -f "$HOME_APP/tunnel.log" ]; then
  URL="$(grep -oE 'https://[a-zA-Z0-9.-]+\.trycloudflare\.com' "$HOME_APP/tunnel.log" | tail -1 || true)"
fi

if [ -n "$URL" ]; then
  echo "$URL" > "$URL_FILE"
  echo "Current URL:"
  echo "  $URL"
else
  echo "No URL found yet. Wait ~20s and retry, or:"
  echo "  journalctl -u ilumico-tunnel -n 50 --no-pager"
  echo "  journalctl -u ilumico-ngrok -n 50 --no-pager"
fi
