# Status — Unshifty

**Last updated:** 2026-05-09 17:10 AEST
**Last session:** Merged the Anchor Chrome Buttons UX/UI handoff into main (`830be50`); 65/65 tests green; canonical install rebuilt from main; worktree pruned and feature branch deleted.

## Current state
- Active branch: `main` at `830be50`. Single worktree at `/Users/gaston/Projects/unshifty-app`. Working tree clean.
- `swift test` green: 65 tests, 0 failures (2026-05-09 16:52).
- `~/Applications/Unshifty.app` is the canonical install target and was rebuilt from main — About panel reads `main @ 830be50`.
- Anchor chrome design handoff is fully shipped: orbit reduced from 9 buttons to 5 + transport (Lock/Float demoted; Speed at standard size with tap-opens-slider; Font ± as a single segmented capsule; Mirror H/V relocated to right-click → Camera; Hints (?) relocated to Help → Show Gesture Hints). Hover, focus ring (Tab navigable), graphite-disabled state, and `accessibilityReduceMotion` honoured across both `KeycapButton` and `KeycapSegmentedPair`. New generic `KeycapSliderPopover` powers both Speed-tap and Font-long-press popovers.
- Empty-state hero shipped 2026-05-08 (commit `3acb9ec`); the two biggest pre-launch UX gaps are now closed.
- Anchor scroll/rewind geometry remains verified per `docs/VIEWPORT_GEOMETRY.md` — last touched 2026-05-06.

## Recently changed
- Merge commit `830be50` brought four commits onto main:
  - `86e7f8b` — Anchor chrome handoff items 1–12 (5 source files, +326/-164).
  - `5c4672b` — STATUS / NEXT / activity log update (since superseded by this snapshot).
  - `54f58a6` — KeycapSegmentedPair per-segment hover + focus + key activation.
  - `b9077ff` — LEARNINGS entries: design-handoff doc format + anchor-owns-controls rule.

## Known issues / blockers
- **Distribution still unsigned** — `DEVELOPER_ID_APPLICATION` and `NOTARYTOOL_PROFILE` not configured. This is the standing blocker for shipping to users; see `NEXT.md`.
- Older Dock launchers may still point at a per-checkout `dist/Unshifty.app`. Drag `~/Applications/Unshifty.app` into the Dock and remove the stale entry.
- Recorded design-doc deviation: Mirror H/V was deliberately *not* duplicated into Settings → Anchor (`PreferencesSheet.swift:5` says the anchor itself owns mirror; LEARNINGS 2026-05-09 captures the rule).
