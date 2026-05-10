# Status — Unshifty

**Last updated:** 2026-05-10 20:50 AEST
**Last session:** Made build/install/open the default closeout for future theme and palette changes so visual updates are immediately reviewable in the app.

## Current state
- `main` contains the current pre-launch native macOS app architecture: SwiftPM executable, SwiftUI/AppKit UI, hand-mirrored theme presets, and local docs as the agent collaboration layer.
- `AGENTS.md` now follows the canonical repo-agent structure and explicitly points design work to `DESIGN.md` as the source of truth.
- `DESIGN.md` documents the current six preset system, including the corrected preset-color contract, the Toxic Dark and Tokyo Night reference-image palettes, and the rule that raw color hexes live only in token definition surfaces.
- `docs/VIEWPORT_GEOMETRY.md` remains active as the Anchor geometry standard, not a stale handoff.
- The old rename plan, completed Anchor chrome handoff, unused asset catalog, and unused script-library export helper were removed.

## Recently changed
- Updated `brand/themes/cobalt_dark.yaml` so the stable `cobalt_dark` preset displays as Tokyo Night, uses Bright Red Plus `#F92424` as `primary`, and uses dark burgundy `#330414` as `ink`.
- Mirrored the Tokyo Night palette and display name in `Sources/Unshifty/ThemePresets.swift`.
- Updated `DESIGN.md` to document Tokyo Night as the next reference-red palette while preserving the one-theme-at-a-time workflow.
- Added `ThemeTests.testCobaltDarkDisplaysAsTokyoNightAndUsesReferencePalette` and allowed Tokyo Night's reference-red prompter pairing to use the same AA floor as Toxic Dark.
- Updated `AGENTS.md` and `NEXT.md` so future theme/palette changes default to running tests, `./scripts/build-app.sh`, and launching the installed app for immediate visual review.

## Validation
- `swift test --filter ThemeTests` passed: 30 tests, 0 failures.
- `swift test` passed: 95 tests, 0 failures.
- Docs-only workflow update after the Tokyo Night commit; no additional test run required.

## Known issues / blockers
- No active blocker.
- Remaining theme palettes still need distinct refreshes later, one at a time, with a fresh brief/reference per theme.
