# Status — Unshifty

**Last updated:** 2026-05-02 22:34 AEST
**Last session:** Completed the pre-launch product rename to Unshifty and renamed the resizable reading circle feature to the Anchor.

## Current state
- Active branch: `main`.
- SwiftPM package, executable target, test target, source directory, tests directory, bundle metadata, launcher, icon assets, and docs now use `Unshifty`.
- Main bundle identifier is now `com.gaston.unshifty`.
- Anchor feature settings now persist under `anchor.*` UserDefaults keys.
- `swift build` and `swift test` pass after the rename.

## Recently changed
- `Package.swift` and `Sources/Unshifty/` — package/target/module rename.
- `Resources/Info.plist`, `Resources/LauncherInfo.plist`, `Resources/Unshifty.icns`, `Resources/Unshifty.iconset/` — bundle identity and icon rename.
- `scripts/build-app.sh`, `scripts/UnshiftyLauncher.swift`, `scripts/generate-icons.sh`, `scripts/generate-unshifty-icon.swift` — bundle/launcher build path rename.
- `Sources/Unshifty/AnchorSettings.swift`, `Sources/Unshifty/AnchorContextMenu.swift`, `Sources/Unshifty/InlineAnchorTextEditor.swift`, and related call sites — feature rename to Anchor.
- `README.md`, `NEXT.md`, `LEARNINGS.md`, `_ACTIVITY.log`, and `.task-scoper-map.md` — repo-facing docs refreshed for the new names.

## Known issues / blockers
- Existing scroll/rewind geometry behavior still needs a separate live visual pass; this session intentionally stayed scoped to naming and bundle identity.
- Developer scripts stored under the previous Application Support folder need a one-time manual copy into the new `Unshifty` folder if they should be kept.
