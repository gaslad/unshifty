# Status — Unshifty

**Last updated:** 2026-05-10 21:36 AEST
**Last session:** Updated Toxic Light to the Cream Vanilla reference palette while keeping the repo closeout clean.

## Current state
- `main` contains the current pre-launch native macOS app architecture: SwiftPM executable, SwiftUI/AppKit UI, hand-mirrored theme presets, and local docs as the agent collaboration layer.
- `AGENTS.md` now follows the canonical repo-agent structure and explicitly points design work to `DESIGN.md` as the source of truth.
- `DESIGN.md` documents the current six preset system, including the corrected preset-color contract, the Toxic Dark, Toxic Light, Forest Dark, and Tokyo Night reference-image palettes, and the rule that raw color hexes live only in token definition surfaces.
- `docs/VIEWPORT_GEOMETRY.md` remains active as the Anchor geometry standard, not a stale handoff.
- The old rename plan, completed Anchor chrome handoff, unused asset catalog, and unused script-library export helper were removed.

## Recently changed
- Updated `brand/themes/toxic_light.yaml` so Toxic Light uses Cream Vanilla `#EFE6DE` as `paper` / prompter background and dark red `#8E1B12` as `primary` / prompter text.
- Mirrored the Toxic Light reference palette in `Sources/Unshifty/ThemePresets.swift`.
- Updated `DESIGN.md` and `ThemeTests` to document and guard the Toxic Light reference pairing.

## Validation
- `swift test --filter ThemeTests` passed: 32 tests, 0 failures.
- `swift test` passed: 97 tests, 0 failures.
- Clean installed-app build/open verification is part of this closeout and will be reported in the final response.

## Known issues / blockers
- No active blocker.
- Remaining theme palettes still need distinct refreshes later, one at a time, with a fresh brief/reference per theme.
