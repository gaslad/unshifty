#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ICONSET="$ROOT/Resources/Unshifty.iconset"
ICNS="$ROOT/Resources/Unshifty.icns"

if [[ -f "$ICNS" && "$ROOT/scripts/generate-unshifty-icon.swift" -ot "$ICNS" ]]; then
  exit 0
fi

rm -rf "$ICONSET"
mkdir -p "$ICONSET"
swift "$ROOT/scripts/generate-unshifty-icon.swift" "$ICONSET"
iconutil -c icns "$ICONSET" -o "$ICNS"
