# Status — Unshifty

**Last updated:** 2026-05-19 12:21 AEST
**Last session:** implemented a native tabbed Settings window, fast-forwarded it to `main`, rebuilt the installed local app, and verified the Settings window opens on Appearance.

## Current state
- Active branch is `main`.
- `codex/settings-tabs` points at the same commit as `main` for this Settings task.
- Settings now uses a native macOS top tab row with `Appearance`, `Controls`, and `Remote`.
- `Appearance` contains the theme picker, `Controls` contains the global hotkey and menu-bar toggles, and `Remote` contains the game-controller toggle.
- Settings explicitly defaults back to `Appearance` on open so macOS tab restoration does not leave the window on `Remote`.
- `DESIGN.md` now names the theme picker location as **Settings → Appearance**.
- Installed local app was rebuilt from clean `main` and installed at `/Users/gaston/Applications/Unshifty.app` with build stamp `main @ 2f74d6c (2026-05-19 12:18)`.
- Before this task, 16 dirty context-menu/control-fix paths were checkpointed to `codex/dirty-checkpoint-2026-05-19-1210`; that branch is preserved but is not merged into current `main` or the currently installed app.
- `codex/dirty-checkpoint-2026-05-18-2222` remains as the safety checkpoint branch for the earlier dirty snapshot.

## Recently changed
- `Sources/Unshifty/PreferencesSheet.swift` now wraps settings content in a native `TabView` with labeled SF Symbol tabs.
- `Sources/Unshifty/PreferencesSheet.swift` splits settings into focused grouped forms for Appearance, Controls, and Remote while keeping the window inside the 480–560px settings-sheet design envelope.
- `Sources/Unshifty/ThemePickerView.swift` updates its code comment to `Settings → Appearance`.
- `DESIGN.md` updates the theme preset location from `Preferences → Theme` to `Settings → Appearance`.

## Validation
- `swift test` passed with 125/125 tests green on `main`.
- `git diff --check` passed.
- `./scripts/build-app.sh --local` completed and installed `/Users/gaston/Applications/Unshifty.app`.
- `/Users/gaston/Projects/_tools/bin/app-build-identity-check --app /Users/gaston/Applications/Unshifty.app --expect-bundle-id com.gaston.unshifty --expect-name Unshifty` passed and reported build stamp `main @ 2f74d6c (2026-05-19 12:18)`.
- `open -n /Users/gaston/Applications/Unshifty.app` launched the installed app.
- System Events accessibility inspection confirmed the Settings window title is `Appearance` and the toolbar buttons are `Appearance`, `Controls`, and `Remote`.

## Known issues / blockers
- The checkpointed branch `codex/dirty-checkpoint-2026-05-19-1210` contains the prior dirty context-menu/control-fix work. It needs an explicit review/merge-or-park decision before assuming those changes are part of current `main`.
- LemonSqueezy store approval remains an external launch blocker from the prior session: store `375001` was still `activation_status: in_review`, `test_mode: true`, and `live_mode_enabled: false` at the last check on 2026-05-18 20:14 AEST.
