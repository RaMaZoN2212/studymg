#!/usr/bin/env bash
# Optional: Cloudflare quick tunnel (URL may change after reboot)
set -euo pipefail

cd /tmp
ARCH="$(uname -m)"
case "$ARCH" in
  x86_64|amd64) FILE="cloudflared-linux-amd64.deb" ;;
  aarch64|arm64) FILE="cloudflared-linux-arm64.deb" ;;
  *) echo "Unknown CPU arch: $ARCH"; exit 1 ;;
esac

echo "==> Downloading cloudflared ($FILE)"
curl -fsSL -o cloudflared.deb "https://github.com/cloudflare/cloudflared/releases/latest/download/$FILE"
echo "==> Installing"
sudo dpkg -i cloudflared.deb || sudo apt-get install -f -y
cloudflared --version
echo
echo "Done. For a changing free URL use scripts/05_make_tunnel_service.sh"
echo "Prefer a fixed free URL? Use ngrok scripts 07 + 08 instead."
