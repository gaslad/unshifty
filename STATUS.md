# Status — LookLens Teleprompter

**Last updated:** 2026-04-30 12:44
**Last session:** Refined the lens chrome and fade UI so small controls are less crowded and fade tint blends with the chosen background.

## Current state
- Active branch: `tribal-ux`.
- `swift test` is clean: 42 tests passing.
- Working tree has uncommitted UI, learning, and handoff updates.
- Lens controls now use orbiting icon buttons plus a centered lower stack for WPM, font size, and transport.
- Fade still uses the existing alpha mask for readability; the visible tint is now circular and based on `appearance.backgroundColor`.

## Recently changed
- `Sources/LookLensTeleprompter/EdgeChromeOverlay.swift` — orbital icon placement, always-visible WPM/font steppers, inline transport row, fade-preview drag state.
- `Sources/LookLensTeleprompter/TeleprompterViewport.swift` — circular background-colored fade overlay, shared fade gradient stops, inline-editor overlay parity.
- `Sources/LookLensTeleprompter/Appearance.swift` — non-persisted `fadePreviewActive` state.
- `LEARNINGS.md` — durable UI lessons for lens-shaped fade affordances and compact lens controls.

## Known issues / blockers
- Live visual pass still needed in the running app after the background-colored fade change.
- Fade opacity may need tuning across very dark, bright, or transparent background choices.
- Current edits are not committed.
