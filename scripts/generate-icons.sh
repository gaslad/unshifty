#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ICONSET="$ROOT/Resources/Unshifty.iconset"
ICNS="$ROOT/Resources/Unshifty.icns"

make_icns() {
  local iconset="$1"
  local icns="$2"
  if ! iconutil -c icns "$iconset" -o "$icns"; then
    python3 - "$iconset/icon_512x512@2x.png" "$icns" <<'PY'
from PIL import Image
import sys

Image.open(sys.argv[1]).save(sys.argv[2], format="ICNS")
PY
  fi
}

if [[ -f "$ICNS" && "$ROOT/scripts/generate-unshifty-icon.swift" -ot "$ICNS" ]]; then
  app_icon_current=1
else
  app_icon_current=0
fi

if [[ "$app_icon_current" == "0" ]]; then
  rm -rf "$ICONSET"
  mkdir -p "$ICONSET"
  swift "$ROOT/scripts/generate-unshifty-icon.swift" "$ICONSET"
  make_icns "$ICONSET" "$ICNS"
fi
