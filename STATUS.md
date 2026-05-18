# Status — Unshifty

**Last updated:** 2026-05-18 22:29 AEST
**Last session:** added draggable Anchor-ring placement and merged it with the prior tutorial/editor/fullscreen checkpoint.

## Current state
- Active branch is `codex/draggable-red-ring`.
- The branch is clean in git before this handoff update and contains:
  - `5455310` — checkpoint of the previous default transcript, editor Save, cleanup-label, and fullscreen work.
  - `9a9da1b` — draggable Anchor-ring placement.
  - `b08ccd7` — merge commit stacking the previous checkpoint and draggable-ring work together.
- `codex/dirty-checkpoint-2026-05-18-2222` remains as the safety checkpoint branch for the pre-existing dirty work.
- The installed local app was rebuilt from the combined branch with `./scripts/build-app.sh --local`.

## Recently changed
- `Sources/Unshifty/AnchorSettings.swift` now stores Anchor center X/Y as persisted window-relative ratios and clamps the center so the ring stays inside the window.
- `Sources/Unshifty/ContentView.swift` positions the Teleprompter viewport, edge chrome, and empty state from the stored Anchor center instead of always forcing center-screen placement.
- `Sources/Unshifty/TeleprompterViewport.swift` adds a drag gesture to the Anchor setup layer so dragging the visible red ring moves the whole Anchor; the existing resize handle and pinch resize path remain.
- `Tests/UnshiftyTests/AnchorSettingsTests.swift` covers default center placement, clamping, and ratio-based persistence.
- The previously accepted editor/tutorial/fullscreen changes are present on this branch after the checkpoint merge.

## Validation
- `swift test --filter AnchorSettingsTests` passed.
- `swift test` passed with 124/124 tests green on the combined branch.
- `./scripts/build-app.sh --local` completed and installed `/Users/gaston/Applications/Unshifty.app`.
- Installed app visual QA confirmed:
  - the app opens fullscreen from the merged fullscreen change,
  - accessibility exposes `Move Anchor` with help text `Drag the ring to move the Anchor`,
  - dragging the red ring moves the Anchor and attached edge chrome together,
  - the test drag changed persisted `anchor.centerXRatio` / `anchor.centerYRatio`,
  - local app preferences were reset back to centered ratios after QA.

## Known issues / blockers
- This branch has not been merged to `main` yet.
- LemonSqueezy store approval remains an external launch blocker from the prior session: store `375001` was still `activation_status: in_review`, `test_mode: true`, and `live_mode_enabled: false` at the last check on 2026-05-18 20:14 AEST.
