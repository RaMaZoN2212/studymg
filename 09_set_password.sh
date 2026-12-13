#!/usr/bin/env bash
# Set the same password for all admin accounts on the Mint PC
set -euo pipefail

NEW_PW="${1:-}"
if [ -z "$NEW_PW" ]; then
  echo "Usage: bash $0 'your-new-password'"
  echo "Example: bash $0 '901666360r'"
  exit 1
fi
if [ "${#NEW_PW}" -lt 10 ]; then
  echo "Password must be at least 10 characters (letters + digits)"
  exit 1
fi

HOME_APP="$HOME/ilumico"
cd "$HOME_APP/app"
# shellcheck disable=SC1091
source .venv/bin/activate
set -a
# shellcheck disable=SC1091
source "$HOME_APP/.env"
set +a

export ILUMICO_SET_PW="$NEW_PW"
python3 <<'PY'
import os
from auth import list_admins, set_admin_password, password_strength_ok

pw = os.environ.get("ILUMICO_SET_PW") or ""
if not password_strength_ok(pw):
    raise SystemExit("Weak password: need 10+ chars with letters and digits")

admins = list_admins()
if not admins:
    raise SystemExit("No admin accounts found")

ok = []
for a in admins:
    name = a["username"]
    if set_admin_password(name, pw):
        ok.append(name)
    else:
        print("Failed:", name)

print("Updated:", ", ".join(ok))
print("Login with one of those usernames + your new password.")
print("(Use toni / mike / ramazon — usually not admin)")
PY

if grep -q '^ILUMICO_HTTPS=' "$HOME_APP/.env" 2>/dev/null; then
  sed -i 's/^ILUMICO_HTTPS=.*/ILUMICO_HTTPS=0/' "$HOME_APP/.env"
else
  echo 'ILUMICO_HTTPS=0' >> "$HOME_APP/.env"
fi

sudo systemctl restart ilumico 2>/dev/null || true
echo
echo "Open http://127.0.0.1:8080 and login."
