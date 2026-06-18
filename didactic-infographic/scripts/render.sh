#!/usr/bin/env bash
# Render an infographic HTML file to a high-resolution PNG using headless Chrome.
#
# Usage:
#   bash render.sh <input.html> <output.png> [width] [height]
#
# Defaults to 1840x1060 (landscape) and renders at 2x device scale for crispness,
# so a 1840x1060 page yields a 3680x2120 PNG.
set -euo pipefail

IN="${1:?usage: render.sh <input.html> <output.png> [width] [height]}"
OUT="${2:?usage: render.sh <input.html> <output.png> [width] [height]}"
W="${3:-1840}"
H="${4:-1060}"

# Resolve an absolute file:// URL (Chrome needs one).
ABS="$(cd "$(dirname "$IN")" && pwd)/$(basename "$IN")"

# Find a Chrome/Chromium binary.
BIN=""
for c in google-chrome google-chrome-stable chromium chromium-browser chrome; do
  if command -v "$c" >/dev/null 2>&1; then BIN="$c"; break; fi
done
if [ -z "$BIN" ]; then
  echo "ERROR: no Chrome/Chromium binary found (tried google-chrome, chromium, ...)." >&2
  exit 1
fi

"$BIN" --headless=new --disable-gpu --no-sandbox --hide-scrollbars \
  --force-device-scale-factor=2 --window-size="${W},${H}" \
  --screenshot="$OUT" "file://${ABS}" 2>/dev/null

if [ -f "$OUT" ]; then
  echo "Rendered: $OUT  (page ${W}x${H} @2x)"
else
  echo "ERROR: render failed, no output produced." >&2
  exit 1
fi
