# Next — Unshifty

**Move Mirror H and Mirror V out of the orbital chrome into the right-click Anchor menu and Settings, then remove the orbit buttons.**

**Intelligence:** Medium
**Effort:** Medium
**Best-fit agent:** Codex — the task is a scoped SwiftUI/AppKit implementation already specified in the repo’s design handoff.

## Why
The GitHub/release housekeeping is finished. The clearest remaining product task is the existing tertiary-control cleanup in `docs/ANCHOR_BUTTONS_HANDOFF.md`: mirror toggles do not belong on the orbital surface, and moving them into `AnchorContextMenu` plus Settings reduces chrome clutter without changing the core reading interaction.

## How to start
- Read `docs/ANCHOR_BUTTONS_HANDOFF.md`, especially item 2 in the implementation punch list.
- Inspect `Sources/Unshifty/AnchorContextMenu.swift`, `Sources/Unshifty/EdgeChromeOverlay.swift`, and the anchor-related settings surface in `Sources/Unshifty/SettingsView.swift`.
- Remove `mirrorHButton`, `mirrorVButton`, and their orbit positions after equivalent controls exist in the menu and Settings.
- Run `swift test` after the UI/control wiring changes.

## Done when
- Mirror H and Mirror V are available from the Anchor right-click menu.
- Equivalent mirror controls exist in Settings under the Anchor-related section.
- The two mirror orbit buttons are gone and `swift test` passes.
