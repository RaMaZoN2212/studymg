ilumico — Mint deploy pack
==========================
Built: 2026-12-12 19:38
Source: C:\Users\ramazon\Desktop\projects\shopmanagment
(= the app you run on Windows with _run_flask.py / port 5000)

LAYOUT AFTER UNZIP
  ilumico_mint_deploy1/
    app/               current program code + templates + css
    data/              current shop.db + product photos
    scripts/
    START_HERE.txt
    README_EN.txt

LOGIN: toni / mike / ramazon
PASSWORD: 901666360r

FIRST INSTALL
  chmod +x ~/Desktop/ilumico_mint_deploy1/scripts/*.sh
  bash ~/Desktop/ilumico_mint_deploy1/scripts/00_stop_cleanup.sh
  bash ~/Desktop/ilumico_mint_deploy1/scripts/01_install.sh
  bash ~/Desktop/ilumico_mint_deploy1/scripts/04_make_service.sh
  Open http://127.0.0.1:8080

UPDATE CODE ONLY (keep Mint DB)
  rsync -a ~/Desktop/ilumico_mint_deploy1/app/ ~/ilumico/app/
  sudo systemctl restart ilumico
  Ctrl+F5 in browser

REPLACE MINT DATA WITH THIS WINDOWS DATA
  sudo systemctl stop ilumico
  cp ~/ilumico/data/shop.db ~/ilumico/data/shop.db.bak
  rsync -a --delete ~/Desktop/ilumico_mint_deploy1/data/ ~/ilumico/data/
  sudo systemctl start ilumico

PUBLIC URL — see scripts 03/05 (Cloudflare) or 07/08 (ngrok)