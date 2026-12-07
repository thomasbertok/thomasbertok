#!/usr/bin/env bash
# Regenerates the share card (assets/og-image.png) and the favicons from scripts/*.html.
# Needs Google Chrome and Python 3 with Pillow (pip install pillow). Run from anywhere.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CHROME="${CHROME:-/Applications/Google Chrome.app/Contents/MacOS/Google Chrome}"
PORT=8795
TMP="$(mktemp -d)"

cd "$ROOT"
python3 -m http.server "$PORT" >/dev/null 2>&1 &
SERVER=$!
disown "$SERVER"
trap 'kill "$SERVER" 2>/dev/null || true; rm -rf "$TMP"' EXIT
sleep 1

shot() { # page size output
  "$CHROME" --headless=new --disable-gpu --hide-scrollbars --virtual-time-budget=4000 \
    --window-size="$2" --screenshot="$3" "http://localhost:$PORT/scripts/$1" 2>/dev/null
}

shot og-card.html 1200,630 assets/og-image.png
shot icon.html 512,512 "$TMP/icon-512.png"

python3 - "$TMP/icon-512.png" <<'PY'
import sys
from PIL import Image

src = Image.open(sys.argv[1]).convert("RGB")
src.resize((180, 180), Image.LANCZOS).save("assets/apple-touch-icon.png", optimize=True)
src.resize((32, 32), Image.LANCZOS).save("assets/favicon-32.png", optimize=True)
src.save("favicon.ico", sizes=[(16, 16), (32, 32), (48, 48)])
PY

echo "Wrote assets/og-image.png, assets/apple-touch-icon.png, assets/favicon-32.png, favicon.ico"
