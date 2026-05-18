# Status — Unshifty

**Last updated:** 2026-05-19 09:19 AEST
**Last session:** landed `codex/draggable-red-ring` to `main` and reran validation/build/open from `main`.

## Current state
- Active branch is `main`.
- `main` now includes the draggable Anchor-ring work plus the prior tutorial/editor/fullscreen updates via fast-forward to commit `79a2082`.
- `codex/dirty-checkpoint-2026-05-18-2222` remains as the safety checkpoint branch for the earlier dirty snapshot.
- The installed local app was rebuilt from `main` with `./scripts/build-app.sh --local`.

## Recently changed
- `Sources/Unshifty/AnchorSettings.swift` now stores Anchor center X/Y as persisted window-relative ratios and clamps the center so the ring stays inside the window.
- `Sources/Unshifty/ContentView.swift` positions the Teleprompter viewport, edge chrome, and empty state from the stored Anchor center instead of always forcing center-screen placement.
- `Sources/Unshifty/TeleprompterViewport.swift` adds a drag gesture to the Anchor setup layer so dragging the visible red ring moves the whole Anchor; the existing resize handle and pinch resize path remain.
- `Tests/UnshiftyTests/AnchorSettingsTests.swift` covers default center placement, clamping, and ratio-based persistence.
- The previously accepted editor/tutorial/fullscreen changes are now on `main`.

## Validation
- `swift test` passed with 124/124 tests green on `main`.
- `./scripts/build-app.sh --local` completed and installed `/Users/gaston/Applications/Unshifty.app`.
- Installed app visual QA confirmed:
  - the app opens fullscreen from the landed fullscreen change,
  - accessibility exposes `Move Anchor` with help text `Drag the ring to move the Anchor`,
  - dragging the red ring moves the Anchor and attached edge chrome together,
  - local app preferences were reset back to centered ratios (`0.5`, `0.5`) after QA.

## Known issues / blockers
- LemonSqueezy store approval remains an external launch blocker from the prior session: store `375001` was still `activation_status: in_review`, `test_mode: true`, and `live_mode_enabled: false` at the last check on 2026-05-18 20:14 AEST.
