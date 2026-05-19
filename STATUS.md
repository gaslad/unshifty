# Status — Unshifty

**Last updated:** 2026-05-19 12:43 AEST
**Last session:** integrated the checkpointed context-menu/control-fix work onto current `main`, rebuilt the installed local app, and verified the reader right-click menu is active.

## Current state
- Active branch is `main`.
- `codex/settings-all-controls` was fast-forwarded into `main` at `427f94d`.
- `codex/context-menu-checkpoint-integration` was fast-forwarded into `main` at `99da19a`.
- The useful code/test content from `codex/dirty-checkpoint-2026-05-19-1210` is now integrated into `main`; its stale handoff file edits were intentionally not merged.
- Settings now uses a native macOS top tab row with `Appearance`, `Reading`, `Anchor`, `Controls`, and `Remote`.
- `Appearance` contains theme, script text size, text color, alignment, font, weight, background color, background opacity, and theme color reset controls.
- `Reading` contains speed, progress bar, rewind countdown, countdown seconds, fade toggle, and fade amount controls.
- `Anchor` contains Anchor size, lock, overlay float, Anchor ring, mirror, and reset-position controls.
- `Controls` contains the global hotkey and menu-bar toggles, and `Remote` contains the game-controller toggle.
- Settings explicitly defaults back to `Appearance` on open so macOS tab restoration does not leave the window on `Remote`.
- `DESIGN.md` now documents the native top-toolbar Settings tab model and current tab names.
- Right-click menus are now context-sensitive for the reader, progress bar, editor body, script rows, and empty canvas.
- Reader right-clicks expose playback-state actions, restart, checkpoint, speed, `Customize look`, and `Open script editor`.
- The progress bar can jump/play from a target point and set/clear loop bounds.
- The editor body uses an AppKit-backed text editor to offer selection-aware cleanup, trim, highlight, pause, paste, and delete actions.
- Ring keycaps keep left-click behavior while right-clicking opens Settings, opacity, or font-size popovers without taking hover/left-click hit testing.
- Installed local app was rebuilt from clean `main` and installed at `/Users/gaston/Applications/Unshifty.app` with build stamp `main @ 99da19a (2026-05-19 12:42)`.
- `codex/dirty-checkpoint-2026-05-18-2222` remains as the safety checkpoint branch for the earlier dirty snapshot.

## Recently changed
- `Sources/Unshifty/PreferencesSheet.swift` now exposes the main persisted controls across Appearance, Reading, Anchor, Controls, and Remote tabs.
- `Sources/Unshifty/PreferencesSheet.swift` adds a reusable settings slider row for compact native grouped forms.
- `Sources/Unshifty/UnshiftyApp.swift` injects `Appearance`, `PlaybackEngine`, and `AnchorSettings` into the Settings scene.
- `DESIGN.md` records the native macOS Settings scene with top toolbar tabs as the settings-navigation standard.
- `Sources/Unshifty/AnchorContextMenu.swift`, `Sources/Unshifty/ContentView.swift`, and `Sources/Unshifty/EdgeChromeOverlay.swift` now own context-specific right-click actions.
- `Sources/Unshifty/RightClickActionView.swift` adds right-click-only AppKit event-monitor and popover bridges.
- `Sources/Unshifty/ScriptBodyTextEditor.swift` adds the selection-aware AppKit script body editor.
- `Sources/Unshifty/PlaybackEngine.swift` adds checkpoint, loop range, progress-to-offset, and clamped readable offset helpers.
- `Sources/Unshifty/ScriptLibrary.swift` can create uniquely titled scripts from supplied pasted/imported body text.
- Playback, script-library, and theme tests cover the new checkpoint/loop/progress/title/color-menu behavior.

## Validation
- `swift test` passed with 131/131 tests green on `main`.
- `git diff --check` passed.
- `./scripts/build-app.sh --local` completed and installed `/Users/gaston/Applications/Unshifty.app`.
- `/Users/gaston/Projects/_tools/bin/app-build-identity-check --app /Users/gaston/Applications/Unshifty.app --expect-bundle-id com.gaston.unshifty --expect-name Unshifty` passed and reported build stamp `main @ 99da19a (2026-05-19 12:42)`.
- `open -n /Users/gaston/Applications/Unshifty.app` launched the installed app.
- System Events accessibility inspection confirmed the Settings window title is `Appearance`, size is `560x728`, and toolbar buttons are `Appearance`, `Reading`, `Anchor`, `Controls`, and `Remote`.
- Computer Use right-clicked the reader and confirmed the context menu contains `Play from here`, `Restart`, `Set checkpoint`, `Adjust speed`, `Customize look`, and `Open script editor`, including nested theme-derived text/background color menus.

## Known issues / blockers
- LemonSqueezy store approval remains an external launch blocker from the prior session: store `375001` was still `activation_status: in_review`, `test_mode: true`, and `live_mode_enabled: false` at the last check on 2026-05-18 20:14 AEST.
