#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SWIFT_BUILD=(swift build -c release --arch arm64 --package-path "$ROOT")
APP="$ROOT/dist/Unshifty.app"
CONTENTS="$APP/Contents"
MACOS="$CONTENTS/MacOS"
RESOURCES="$CONTENTS/Resources"
ENTITLEMENTS="$ROOT/Resources/Teleprompter.entitlements"
METAL_SOURCE="$ROOT/Sources/Unshifty/LensOpticEffect.metal"

"$ROOT/scripts/generate-icons.sh"
"${SWIFT_BUILD[@]}"
BIN_PATH="$("${SWIFT_BUILD[@]}" --show-bin-path)"

rm -rf "$APP"
mkdir -p "$MACOS" "$RESOURCES"

cp "$BIN_PATH/Unshifty" "$MACOS/Unshifty"
cp "$ROOT/Resources/Info.plist" "$CONTENTS/Info.plist"
cp "$ROOT/Resources/Unshifty.icns" "$RESOURCES/Unshifty.icns"

chmod +x "$MACOS/Unshifty"

compile_metal_shaders() {
  if [[ ! -f "$METAL_SOURCE" ]]; then
    return 0
  fi

  local metal_bin=""
  local metallib_bin=""
  local mounted_toolchain="/Volumes/MetalToolchainCryptex/Metal.xctoolchain/usr/bin"

  if [[ ! -x "$mounted_toolchain/metal" || ! -x "$mounted_toolchain/metallib" ]]; then
    local metal_dmg
    metal_dmg="$(find /System/Library/AssetsV2/com_apple_MobileAsset_MetalToolchain -path '*/AssetData/Restore/*.dmg' -print -quit 2>/dev/null || true)"
    if [[ -n "$metal_dmg" ]]; then
      hdiutil attach "$metal_dmg" -nobrowse -readonly >/dev/null
    fi
  fi

  if [[ -x "$mounted_toolchain/metal" && -x "$mounted_toolchain/metallib" ]]; then
    metal_bin="$mounted_toolchain/metal"
    metallib_bin="$mounted_toolchain/metallib"
  else
    metal_bin="$(xcrun --find metal 2>/dev/null || true)"
    metallib_bin="$(xcrun --find metallib 2>/dev/null || true)"
  fi

  if [[ -z "$metal_bin" || -z "$metallib_bin" || ! -x "$metal_bin" || ! -x "$metallib_bin" ]]; then
    echo "error: Metal Toolchain unavailable; run 'xcodebuild -downloadComponent MetalToolchain'" >&2
    return 1
  fi

  local sdk_path
  sdk_path="$(xcrun --sdk macosx --show-sdk-path)"
  local metal_build_dir="$ROOT/.build/metal"
  local module_cache="$metal_build_dir/module-cache"
  local air_path="$metal_build_dir/LensOpticEffect.air"

  mkdir -p "$module_cache"
  "$metal_bin" \
    -isysroot "$sdk_path" \
    -fmodules-cache-path="$module_cache" \
    -c "$METAL_SOURCE" \
    -o "$air_path"
  "$metallib_bin" "$air_path" -o "$RESOURCES/default.metallib"
}

compile_metal_shaders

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

echo "$APP"
