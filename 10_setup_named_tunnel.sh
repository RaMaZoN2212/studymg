#!/usr/bin/env bash
# Bind ilumico.org (Cloudflare named tunnel) — fixed URL, survives reboot
# Usage:
#   bash ~/Desktop/ilumico_mint_deploy1/scripts/10_setup_named_tunnel.sh
#   bash ~/Desktop/ilumico_mint_deploy1/scripts/10_setup_named_tunnel.sh ilumico.org
set -euo pipefail

DOMAIN="${1:-ilumico.org}"
TUNNEL_NAME="${2:-ilumico}"
HOME_APP="$HOME/ilumico"
USER_NAME="$(whoami)"
CLOUDFLARED="$(command -v cloudflared || true)"
CFG_DIR="$HOME/.cloudflared"
CFG_FILE="$CFG_DIR/config.yml"

if [ -z "$CLOUDFLARED" ]; then
  echo "cloudflared missing. Install first:"
  echo "  bash ~/Desktop/ilumico_mint_deploy1/scripts/03_install_cloudflared.sh"
  exit 1
fi

echo "==> Domain: $DOMAIN"
echo "==> Tunnel name: $TUNNEL_NAME"
echo
echo "Step A — login Cloudflare (browser will open / show a URL)"
echo "         Use the same Cloudflare account that owns $DOMAIN"
cloudflared tunnel login

echo
echo "==> Create tunnel (ok if it already exists)"
if cloudflared tunnel list 2>/dev/null | grep -qE "[[:space:]]$TUNNEL_NAME[[:space:]]"; then
  echo "Tunnel '$TUNNEL_NAME' already exists"
else
  cloudflared tunnel create "$TUNNEL_NAME"
fi

TUNNEL_ID="$(cloudflared tunnel list | awk -v n="$TUNNEL_NAME" '$2==n {print $1; exit}')"
if [ -z "$TUNNEL_ID" ]; then
  echo "ERROR: cannot find tunnel id for $TUNNEL_NAME"
  cloudflared tunnel list
  exit 1
fi
echo "Tunnel ID: $TUNNEL_ID"

CRED_FILE="$CFG_DIR/${TUNNEL_ID}.json"
if [ ! -f "$CRED_FILE" ]; then
  echo "ERROR: credentials file missing: $CRED_FILE"
  exit 1
fi

echo
echo "==> DNS: $DOMAIN + www.$DOMAIN → this tunnel"
cloudflared tunnel route dns "$TUNNEL_NAME" "$DOMAIN" || true
cloudflared tunnel route dns "$TUNNEL_NAME" "www.$DOMAIN" || true

mkdir -p "$CFG_DIR" "$HOME_APP"
cat > "$CFG_FILE" <<EOF
tunnel: $TUNNEL_ID
credentials-file: $CRED_FILE

ingress:
  - hostname: $DOMAIN
    service: http://127.0.0.1:8080
  - hostname: www.$DOMAIN
    service: http://127.0.0.1:8080
  - service: http_status:404
EOF
echo "==> Wrote $CFG_FILE"

# Prefer HTTPS cookie flag when using real domain
if [ -f "$HOME_APP/.env" ]; then
  if grep -q '^ILUMICO_HTTPS=' "$HOME_APP/.env"; then
    sed -i 's/^ILUMICO_HTTPS=.*/ILUMICO_HTTPS=1/' "$HOME_APP/.env"
  else
    echo 'ILUMICO_HTTPS=1' >> "$HOME_APP/.env"
  fi
  echo "==> Set ILUMICO_HTTPS=1 in $HOME_APP/.env"
fi

# Stop free quick-tunnel so it does not fight the named tunnel
sudo systemctl disable --now ilumico-tunnel 2>/dev/null || true
sudo systemctl disable --now ilumico-ngrok 2>/dev/null || true

sudo tee /etc/systemd/system/ilumico-named-tunnel.service >/dev/null <<EOF
[Unit]
Description=ilumico Cloudflare named tunnel ($DOMAIN)
After=network-online.target ilumico.service
Wants=network-online.target
Requires=ilumico.service

[Service]
Type=simple
User=$USER_NAME
ExecStart=$CLOUDFLARED tunnel --config $CFG_FILE run $TUNNEL_ID
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF

sudo systemctl daemon-reload
sudo systemctl enable ilumico-named-tunnel
sudo systemctl restart ilumico
sudo systemctl restart ilumico-named-tunnel
sleep 2
sudo systemctl --no-pager --full status ilumico-named-tunnel || true

echo "https://$DOMAIN" > "$HOME_APP/public_url.txt"

echo
echo "DONE. Fixed public URL:"
echo "  https://$DOMAIN"
echo "  https://www.$DOMAIN"
echo
echo "Wait 1–3 minutes for DNS, then open the site."
echo "Check tunnel:  sudo systemctl status ilumico-named-tunnel"
echo "Check logs:    journalctl -u ilumico-named-tunnel -n 50 --no-pager"
