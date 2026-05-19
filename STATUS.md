# Status — Unshifty

**Last updated:** 2026-05-19 11:04 AEST
**Last session:** enhanced playback progress UI, rebuilt/launched the installed app, then queued a context-menu rethink for the next session.

## Current state
- Active branch is `main`.
- Progress UI now renders a faded full-width remaining-duration track behind the active progress stroke.
- Unmodified Space still toggles play/pause during normal playback, but when playback is already at the configured script end it restarts from the reset offset and continues playing.
- `codex/dirty-checkpoint-2026-05-18-2222` remains as the safety checkpoint branch for the earlier dirty snapshot.
- Installed local app was rebuilt from `main` with `./scripts/build-app.sh --local` and launched from `/Users/gaston/Applications/Unshifty.app`.

## Recently changed
- `Sources/Unshifty/ContentView.swift` now layers the progress bar as a background track plus foreground active stroke without changing the existing progress calculation.
- `Sources/Unshifty/ContentView.swift` now routes unmodified Space through an end-of-playback check before toggling.
- `Sources/Unshifty/PlaybackEngine.swift` adds end detection and restart helpers based on the configured maximum readable offset.
- `Tests/UnshiftyTests/PlaybackEngineTests.swift` covers restarting from the reset offset after reaching the end.

## Validation
- `swift test` passed with 125/125 tests green on `main`.
- `git diff --check` passed.
- `./scripts/build-app.sh --local` completed and installed `/Users/gaston/Applications/Unshifty.app`.
- `open -n /Users/gaston/Applications/Unshifty.app` launched the installed app; `pgrep -fl Unshifty` showed `/Users/gaston/Applications/Unshifty.app/Contents/MacOS/Unshifty`.
- `/Users/gaston/Projects/_tools/bin/app-build-identity-check --app /Users/gaston/Applications/Unshifty.app --expect-bundle-id com.gaston.unshifty --expect-name Unshifty` passed and reported build stamp `main @ 10445c1 (2026-05-19 10:56)`.

## Known issues / blockers
- Current right-click/context-menu options are out of date after recent development work and need a full product/UI rethink next.
- LemonSqueezy store approval remains an external launch blocker from the prior session: store `375001` was still `activation_status: in_review`, `test_mode: true`, and `live_mode_enabled: false` at the last check on 2026-05-18 20:14 AEST.
