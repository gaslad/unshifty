# Status — Unshifty

**Last updated:** 2026-05-19 12:33 AEST
**Last session:** expanded the native tabbed Settings window with the main persisted reading, appearance, and Anchor controls, fast-forwarded it to `main`, rebuilt the installed local app, and verified the Settings toolbar.

## Current state
- Active branch is `main`.
- `codex/settings-all-controls` was fast-forwarded into `main` at `427f94d`.
- Settings now uses a native macOS top tab row with `Appearance`, `Reading`, `Anchor`, `Controls`, and `Remote`.
- `Appearance` contains theme, script text size, text color, alignment, font, weight, background color, background opacity, and theme color reset controls.
- `Reading` contains speed, progress bar, rewind countdown, countdown seconds, fade toggle, and fade amount controls.
- `Anchor` contains Anchor size, lock, overlay float, Anchor ring, mirror, and reset-position controls.
- `Controls` contains the global hotkey and menu-bar toggles, and `Remote` contains the game-controller toggle.
- Settings explicitly defaults back to `Appearance` on open so macOS tab restoration does not leave the window on `Remote`.
- `DESIGN.md` now documents the native top-toolbar Settings tab model and current tab names.
- Installed local app was rebuilt from clean `main` and installed at `/Users/gaston/Applications/Unshifty.app` with build stamp `main @ 427f94d (2026-05-19 12:30)`.
- Before this task, 16 dirty context-menu/control-fix paths were checkpointed to `codex/dirty-checkpoint-2026-05-19-1210`; that branch is preserved but is not merged into current `main` or the currently installed app.
- `codex/dirty-checkpoint-2026-05-18-2222` remains as the safety checkpoint branch for the earlier dirty snapshot.

## Recently changed
- `Sources/Unshifty/PreferencesSheet.swift` now exposes the main persisted controls across Appearance, Reading, Anchor, Controls, and Remote tabs.
- `Sources/Unshifty/PreferencesSheet.swift` adds a reusable settings slider row for compact native grouped forms.
- `Sources/Unshifty/UnshiftyApp.swift` injects `Appearance`, `PlaybackEngine`, and `AnchorSettings` into the Settings scene.
- `DESIGN.md` records the native macOS Settings scene with top toolbar tabs as the settings-navigation standard.

## Validation
- `swift test` passed with 125/125 tests green on `main`.
- `git diff --check` passed.
- `./scripts/build-app.sh --local` completed and installed `/Users/gaston/Applications/Unshifty.app`.
- `/Users/gaston/Projects/_tools/bin/app-build-identity-check --app /Users/gaston/Applications/Unshifty.app --expect-bundle-id com.gaston.unshifty --expect-name Unshifty` passed and reported build stamp `main @ 427f94d (2026-05-19 12:30)`.
- `open -n /Users/gaston/Applications/Unshifty.app` launched the installed app.
- System Events accessibility inspection confirmed the Settings window title is `Appearance`, size is `560x728`, and toolbar buttons are `Appearance`, `Reading`, `Anchor`, `Controls`, and `Remote`.

## Known issues / blockers
- The checkpointed branch `codex/dirty-checkpoint-2026-05-19-1210` contains the prior dirty context-menu/control-fix work. It needs an explicit review/merge-or-park decision before assuming those changes are part of current `main`.
- LemonSqueezy store approval remains an external launch blocker from the prior session: store `375001` was still `activation_status: in_review`, `test_mode: true`, and `live_mode_enabled: false` at the last check on 2026-05-18 20:14 AEST.
