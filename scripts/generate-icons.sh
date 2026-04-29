#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ICONSET="$ROOT/Resources/LookLens.iconset"
ICNS="$ROOT/Resources/LookLens.icns"

if [[ -f "$ICNS" && "$ROOT/scripts/generate-looklens-icon.swift" -ot "$ICNS" ]]; then
  exit 0
fi

rm -rf "$ICONSET"
mkdir -p "$ICONSET"
swift "$ROOT/scripts/generate-looklens-icon.swift" "$ICONSET"
iconutil -c icns "$ICONSET" -o "$ICNS"
