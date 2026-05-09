# Status — Unshifty

**Last updated:** 2026-05-09 15:28 AEST
**Last session:** Implemented all 12 items of the Anchor Chrome Buttons UX/UI handoff (commit `86e7f8b` on `claude/heuristic-swirles-5a22ba`); built and installed canonical app.

## Current state
- Active branch: `claude/heuristic-swirles-5a22ba` at `86e7f8b` (worktree at `.claude/worktrees/heuristic-swirles-5a22ba`). Main is at `b2f7b76`. Working tree clean.
- Anchor orbit reduced from 9 buttons to 5 + transport (Lock, Float demoted; Speed at standard size with tap-opens-slider; Font ± as a single segmented capsule; Mirror H/V relocated to right-click menu; Hints (?) relocated to Help menu).
- New keycap-system pieces: `KeycapSegmentedPair` (shared bezel, two tap zones), `KeycapSliderPopover` (generic, replaces `SpeedSliderPopover`), `demoted` parameter on `KeycapButton`. Hover, focus ring, graphite-disabled state, and `accessibilityReduceMotion` honoured.
- `~/Applications/Unshifty.app` is up to date with this branch's release build (About panel reads `claude/heuristic-swirles-5a22ba @ 86e7f8b`). Last `swift build` and `./scripts/build-app.sh` both green.
- Anchor scroll/rewind geometry remains verified per `docs/VIEWPORT_GEOMETRY.md` — no geometry math touched this session.
- Distribution still unsigned: `DEVELOPER_ID_APPLICATION` and `NOTARYTOOL_PROFILE` not configured.

## Recently changed
- `Sources/Unshifty/EdgeChromeOverlay.swift` — removed Mirror H/V/Hints from orbit; added `fontPairButton` + font slider popover; speed simplified to tap-opens-slider; demoted Lock/Float to 44 pt at -110°/-70°; deleted `SpeedSliderPopover` and unused `Double.clamped` (now in `KeycapButton.swift`).
- `Sources/Unshifty/KeycapButton.swift` — new `demoted` flag; new `KeycapSegmentedPair` and `KeycapSliderPopover` types; hover state, `@FocusState` focus ring, `.onKeyPress` keyboard activation, graphite-tone disabled swap, `accessibilityReduceMotion`-gated animations.
- `Sources/Unshifty/AnchorContextMenu.swift` — added "Camera" submenu with Mirror Horizontally / Mirror Vertically toggles.
- `Sources/Unshifty/TeleprompterCommands.swift` + `Sources/Unshifty/UnshiftyApp.swift` — "Show Gesture Hints" added to the macOS Help menu; `coachmarks` now passed into `TeleprompterCommands`.

## Known issues / blockers
- Branch `claude/heuristic-swirles-5a22ba` not yet merged into main — visual QA + merge is the open loop. See `NEXT.md`.
- One handoff-doc deviation (recorded for review): Mirror H/V was *not* duplicated into Settings → Anchor. `PreferencesSheet.swift:5` explicitly says the anchor itself owns mirror; adding it to Settings would contradict that rule.
- Items not in scope of this handoff but worth noting: hover/focus on `KeycapSegmentedPair` segments was deferred (the pair gets `accessibilityReduceMotion` only; per-segment hover/focus is a possible follow-up).
- Distribution remains unsigned. Older Dock launchers may still point at a per-checkout `dist/Unshifty.app` — drag `~/Applications/Unshifty.app` into the Dock and remove the stale entry.

## Worktrees and branches
- Active worktrees: `/Users/gaston/Projects/unshifty-app` (main) and `.claude/worktrees/heuristic-swirles-5a22ba` (this session). After merge, the latter is safe to remove via `./scripts/prune-worktrees.sh`.
