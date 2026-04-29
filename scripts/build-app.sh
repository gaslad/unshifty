#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SWIFT_BUILD=(swift build -c release --arch arm64 --package-path "$ROOT")
APP="$ROOT/dist/LookLens Teleprompter.app"
LAUNCHER_APP="$ROOT/dist/LookLens Launcher.app"
CONTENTS="$APP/Contents"
MACOS="$CONTENTS/MacOS"
RESOURCES="$CONTENTS/Resources"
LAUNCHER_CONTENTS="$LAUNCHER_APP/Contents"
LAUNCHER_MACOS="$LAUNCHER_CONTENTS/MacOS"
LAUNCHER_RESOURCES="$LAUNCHER_CONTENTS/Resources"
ENTITLEMENTS="$ROOT/Resources/Teleprompter.entitlements"

"$ROOT/scripts/generate-icons.sh"
"${SWIFT_BUILD[@]}"
BIN_PATH="$("${SWIFT_BUILD[@]}" --show-bin-path)"

rm -rf "$APP"
mkdir -p "$MACOS" "$RESOURCES"

cp "$BIN_PATH/LookLensTeleprompter" "$MACOS/LookLens Teleprompter"
cp "$ROOT/Resources/Info.plist" "$CONTENTS/Info.plist"
cp "$ROOT/Resources/LookLens.icns" "$RESOURCES/LookLens.icns"

chmod +x "$MACOS/LookLens Teleprompter"

if [[ "${LOOKLENS_SKIP_LAUNCHER:-0}" != "1" ]]; then
  rm -rf "$LAUNCHER_APP"
  mkdir -p "$LAUNCHER_MACOS" "$LAUNCHER_RESOURCES"
  xcrun swiftc \
    -target arm64-apple-macos14.0 \
    -O \
    "$ROOT/scripts/LookLensLauncher.swift" \
    -o "$LAUNCHER_MACOS/LookLens Launcher"
  cp "$ROOT/Resources/LauncherInfo.plist" "$LAUNCHER_CONTENTS/Info.plist"
  cp "$ROOT/Resources/LookLens.icns" "$LAUNCHER_RESOURCES/LookLens.icns"
  chmod +x "$LAUNCHER_MACOS/LookLens Launcher"
fi

# ----------------------------------------------------------------------
# Hardened Runtime signing + (optional) notarization
#
# Driven by environment variables — the script is a no-op for signing if
# DEVELOPER_ID_APPLICATION is unset, so unsigned local dev builds keep working
# exactly as before.
#
#   DEVELOPER_ID_APPLICATION  — full identity, e.g.
#                               "Developer ID Application: Acme Inc (TEAMID)"
#   NOTARYTOOL_PROFILE        — keychain profile created with
#                               `xcrun notarytool store-credentials`. Optional;
#                               if unset we sign but skip notarization.
# ----------------------------------------------------------------------
sign_and_notarize() {
  local app_path="$1"
  local sign_id="${DEVELOPER_ID_APPLICATION:-}"
  local notary_profile="${NOTARYTOOL_PROFILE:-}"

  if [[ -z "$sign_id" ]]; then
    echo "  (skipping signing for $app_path — DEVELOPER_ID_APPLICATION not set)"
    return 0
  fi

  echo "  signing $app_path"
  codesign --force --deep \
    --options=runtime \
    --entitlements "$ENTITLEMENTS" \
    --sign "$sign_id" \
    --timestamp \
    "$app_path"

  echo "  verifying signature"
  codesign --verify --strict --verbose=2 "$app_path"

  if [[ -z "$notary_profile" ]]; then
    echo "  (skipping notarization for $app_path — NOTARYTOOL_PROFILE not set)"
    return 0
  fi

  echo "  notarizing $app_path"
  local zip_path="${app_path%.app}.zip"
  /usr/bin/ditto -c -k --keepParent "$app_path" "$zip_path"

  xcrun notarytool submit "$zip_path" \
    --keychain-profile "$notary_profile" \
    --wait

  rm -f "$zip_path"

  echo "  stapling $app_path"
  xcrun stapler staple "$app_path"
}

sign_and_notarize "$APP"
if [[ "${LOOKLENS_SKIP_LAUNCHER:-0}" != "1" ]]; then
  sign_and_notarize "$LAUNCHER_APP"
fi

echo "$APP"
if [[ "${LOOKLENS_SKIP_LAUNCHER:-0}" != "1" ]]; then
  echo "$LAUNCHER_APP"
fi
