# Status — Unshifty

**Last updated:** 2026-05-10 20:37 AEST
**Last session:** Updated the Toxic Dark theme palette from the provided burgundy/red reference image while leaving the other five theme palettes unchanged.

## Current state
- `main` contains the current pre-launch native macOS app architecture: SwiftPM executable, SwiftUI/AppKit UI, hand-mirrored theme presets, and local docs as the agent collaboration layer.
- `AGENTS.md` now follows the canonical repo-agent structure and explicitly points design work to `DESIGN.md` as the source of truth.
- `DESIGN.md` documents the current six preset system, including the corrected preset-color contract, the Toxic Dark reference-image palette, and the rule that raw color hexes live only in token definition surfaces.
- `docs/VIEWPORT_GEOMETRY.md` remains active as the Anchor geometry standard, not a stale handoff.
- The old rename plan, completed Anchor chrome handoff, unused asset catalog, and unused script-library export helper were removed.

## Recently changed
- Updated `brand/themes/toxic_dark.yaml` to use Burgundy Brown `#3C0016` as `ink`, bright reference red `#FF2A27` as `primary`, and red-tinted support colors.
- Mirrored the Toxic Dark palette in `Sources/Unshifty/ThemePresets.swift` so app UI elements that consume the active theme use the new palette consistently.
- Updated `DESIGN.md` to document Toxic Dark as the reference-image palette and clarify that remaining themes keep the old foundation until refreshed one at a time.
- Added `ThemeTests.testToxicDarkUsesReferencePalette` to pin the new Toxic Dark token values and keep YAML/Swift parity guarded.

## Validation
- `swift test --filter ThemeTests` passed: 29 tests, 0 failures.
- `swift test` passed: 94 tests, 0 failures.

## Known issues / blockers
- No active blocker.
- Remaining theme palettes still need distinct refreshes later, one at a time, with a fresh brief/reference per theme.
