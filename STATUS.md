# Status — Unshifty

**Last updated:** 2026-05-10 21:10 AEST
**Last session:** Updated Forest Dark to the Irish Moss reference palette: green background with blue-gray text, while keeping the repo closeout clean.

## Current state
- `main` contains the current pre-launch native macOS app architecture: SwiftPM executable, SwiftUI/AppKit UI, hand-mirrored theme presets, and local docs as the agent collaboration layer.
- `AGENTS.md` now follows the canonical repo-agent structure and explicitly points design work to `DESIGN.md` as the source of truth.
- `DESIGN.md` documents the current six preset system, including the corrected preset-color contract, the Toxic Dark, Forest Dark, and Tokyo Night reference-image palettes, and the rule that raw color hexes live only in token definition surfaces.
- `docs/VIEWPORT_GEOMETRY.md` remains active as the Anchor geometry standard, not a stale handoff.
- The old rename plan, completed Anchor chrome handoff, unused asset catalog, and unused script-library export helper were removed.

## Recently changed
- Updated `brand/themes/forest_dark.yaml` so Forest Dark uses Irish Moss green `#2C461F` as `ink` / prompter background and blue-gray `#95B1AD` as `primary` / prompter text.
- Mirrored the Forest Dark reference palette in `Sources/Unshifty/ThemePresets.swift`.
- Updated `DESIGN.md` and `ThemeTests` to document and guard the Forest Dark AA reference pairing.

## Validation
- `swift test --filter ThemeTests` passed: 31 tests, 0 failures.
- `swift test` passed: 96 tests, 0 failures.
- Final clean installed-app build/open verification to run after this Forest Dark update is committed.

## Known issues / blockers
- No active blocker.
- Remaining theme palettes still need distinct refreshes later, one at a time, with a fresh brief/reference per theme.
