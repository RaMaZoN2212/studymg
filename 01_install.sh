#!/usr/bin/env bash
# Install dependencies + copy app/data to ~/ilumico
set -euo pipefail

APP_DIR="$(cd "$(dirname "$0")/../app" && pwd)"
DATA_DIR="$(cd "$(dirname "$0")/../data" && pwd)"
HOME_APP="$HOME/ilumico"

echo "==> Installing system packages (password required)"
sudo apt update
sudo apt install -y python3 python3-venv python3-pip curl rsync

echo "==> Copying app to $HOME_APP"
mkdir -p "$HOME_APP"
rsync -a --delete "$APP_DIR/" "$HOME_APP/app/"
mkdir -p "$HOME_APP/data"
# Force-replace DB + photos so you do not keep an old system
rsync -a --delete "$DATA_DIR/" "$HOME_APP/data/"

echo "==> Creating Python venv"
cd "$HOME_APP/app"
python3 -m venv .venv
# shellcheck disable=SC1091
source .venv/bin/activate
pip install --upgrade pip
pip install -r requirements-web.txt

if [ ! -f "$HOME_APP/.env" ]; then
  KEY=$(python3 -c "import secrets; print(secrets.token_hex(32))")
  cat > "$HOME_APP/.env" <<EOF
ILUMICO_ENV=production
ILUMICO_DATA=$HOME_APP/data
SECRET_KEY=$KEY
PORT=8080
HOST=0.0.0.0
# Keep 0 for http://127.0.0.1:8080 ; set 1 when using ngrok HTTPS
ILUMICO_HTTPS=0
EOF
  echo "==> Wrote $HOME_APP/.env"
else
  # Ensure HTTPS flag exists for local HTTP login
  if grep -q '^ILUMICO_HTTPS=' "$HOME_APP/.env"; then
    sed -i 's/^ILUMICO_HTTPS=.*/ILUMICO_HTTPS=0/' "$HOME_APP/.env"
  else
    echo 'ILUMICO_HTTPS=0' >> "$HOME_APP/.env"
  fi
fi

echo
echo "Install done."
echo "Next:"
echo "  bash ~/Desktop/ilumico_mint_deploy1/scripts/04_make_service.sh"
echo "Then open http://127.0.0.1:8080"
echo "Login: toni / mike / ramazon   password: 901666360r"
