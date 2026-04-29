# Status — LookLens Teleprompter

**Last updated:** 2026-04-29 20:10
**Last session:** Replaced the lens frame and linear progress bar with a circular red lens/progress control, then rebuilt the app bundle.

## Current state

- Swift Package executable, macOS 14+, arm64 native.
- Git repo is initialized on `main`; baseline commit is `85d2bdb`.
- `swift test` is clean: 31/31 tests passing.
- `./scripts/build-app.sh` completed successfully and refreshed `dist/LookLens Teleprompter.app` plus `dist/LookLens Launcher.app`.
- Normal mode uses a centered resizable window; overlay mode is per-session and no longer persists across relaunch.
- Lens box uses a red circular resize/progress control. While paused, the red circle is the visible drag/pinch resize target; while playing, the circle disappears and a red dot leaves a circular progress trail.
- Lens box no longer has its own separate background fill; it uses the same global window background color/opacity.
- Circular progress completes one full lap when the end of the script reaches the top of the lens.
- Fresh defaults use an approximately 77mm-equivalent circular lens size.
- Script lines use a center-flat cinematic perspective effect: readable through the middle of the lens, with progressively stronger tilt/scale/fade near the top and bottom.
- Controls keep playback/script actions pinned while settings scroll within available height.
- Scripts uses a single `Window` scene instead of a multi-instance `WindowGroup`.

## Recently changed

- `Sources/LookLensTeleprompter/TeleprompterViewport.swift` — replaced the linear progress HUD and red corner handles with a circular lens/progress overlay.
- `Sources/LookLensTeleprompter/TeleprompterViewport.swift` — added circular drag/pinch resizing and circular completion math based on `content height + lens height`.
- `Sources/LookLensTeleprompter/LensSettings.swift` — changed fresh lens defaults to an approximately 77mm-equivalent square/circular size.
- `Sources/LookLensTeleprompter/ControlOverlay.swift` — renamed the HUD toggle to `Progress Circle`.
- `Sources/LookLensTeleprompter/TeleprompterViewport.swift` — added per-line perspective transforms for a cinematic crawl effect while preserving a flat center reading band.
- `Sources/LookLensTeleprompter/WindowConfigurator.swift` — disabled window-background dragging so lens gestures are not interpreted as whole-window movement.
- `dist/LookLens Teleprompter.app` — rebuilt with the latest lens gesture changes.

## Known issues / blockers

- Manual verification still needed in the rebuilt app for paused circle resizing, playing dot/trail progress, global background color behavior, text perspective feel during live scrolling, normal-window resize, Controls recovery, controls scrolling, and single-instance Scripts behavior.
- The menu bar still has duplicate `Window` menus because the app adds a custom `CommandMenu("Window")`.
- HUD empty/end state can show awkward `-0:00` behavior.
- `Appearance.estimatedLineHeight` still ignores text wrapping, so heading nav and progress can drift on long-form scripts.
