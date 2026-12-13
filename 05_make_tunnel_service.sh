#!/usr/bin/env bash
# Optional Cloudflare quick tunnel (free URL may change after reboot)
set -euo pipefail

HOME_APP="$HOME/ilumico"
USER_NAME="$(whoami)"
CLOUDFLARED="$(command -v cloudflared || true)"

if [ -z "$CLOUDFLARED" ]; then
  echo "Install cloudflared first:"
  echo "  bash ~/Desktop/ilumico_mint_deploy1/scripts/03_install_cloudflared.sh"
  exit 1
fi

mkdir -p "$HOME_APP/bin"
WRAPPER="$HOME_APP/bin/ilumico-tunnel.sh"

cat > "$WRAPPER" <<EOF
#!/usr/bin/env bash
set -euo pipefail
HOME_APP="$HOME_APP"
URL_FILE="\$HOME_APP/public_url.txt"
LOG_FILE="\$HOME_APP/tunnel.log"
CLOUDFLARED="$CLOUDFLARED"
mkdir -p "\$HOME_APP"
: > "\$LOG_FILE"
for i in \$(seq 1 60); do
  if curl -fsS "http://127.0.0.1:8080/health" >/dev/null 2>&1 \\
     || curl -fsS "http://127.0.0.1:8080/" >/dev/null 2>&1; then
    break
  fi
  sleep 1
done
stdbuf -oL -eL "\$CLOUDFLARED" tunnel --url http://127.0.0.1:8080 2>&1 \\
  | tee -a "\$LOG_FILE" \\
  | while IFS= read -r line; do
      echo "\$line"
      u=\$(echo "\$line" | grep -oE 'https://[a-zA-Z0-9.-]+\\.trycloudflare\\.com' | head -1 || true)
      if [ -n "\$u" ]; then
        echo "\$u" > "\$URL_FILE"
      fi
    done
EOF
chmod +x "$WRAPPER"

sudo tee /etc/systemd/system/ilumico-tunnel.service >/dev/null <<EOF
[Unit]
Description=ilumico Cloudflare quick tunnel
After=network-online.target ilumico.service
Wants=network-online.target
Requires=ilumico.service

[Service]
Type=simple
User=$USER_NAME
ExecStart=$WRAPPER
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF

sudo systemctl daemon-reload
sudo systemctl enable ilumico-tunnel
sudo systemctl restart ilumico-tunnel

echo "Tunnel started. Check URL with:"
echo "  bash ~/Desktop/ilumico_mint_deploy1/scripts/06_show_url.sh"
