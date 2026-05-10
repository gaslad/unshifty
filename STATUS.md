# Status — Unshifty

**Last updated:** 2026-05-10 21:45 AEST
**Last session:** Updated Vapor Light to Ghost White and renamed Mono Light to Berry Light while keeping the repo closeout clean.

## Current state
- `main` contains the current pre-launch native macOS app architecture: SwiftPM executable, SwiftUI/AppKit UI, hand-mirrored theme presets, and local docs as the agent collaboration layer.
- `AGENTS.md` now follows the canonical repo-agent structure and explicitly points design work to `DESIGN.md` as the source of truth.
- `DESIGN.md` documents the current six preset system, including the corrected preset-color contract, the Toxic Dark, Toxic Light, Forest Dark, Tokyo Night, Vapor Light, and Berry Light reference-image palettes, and the rule that raw color hexes live only in token definition surfaces.
- `docs/VIEWPORT_GEOMETRY.md` remains active as the Anchor geometry standard, not a stale handoff.
- The old rename plan, completed Anchor chrome handoff, unused asset catalog, and unused script-library export helper were removed.

## Recently changed
- Updated `brand/themes/vapor_light.yaml` so Vapor Light uses Ghost White `#F7F7FF` as `paper` / prompter background and deep blue `#29207F` as `ink` / prompter text.
- Updated `brand/themes/mono_light.yaml` display name from Mono Light to Berry Light and set the Berry palette: `#E7B7C2` background with near-black `#120D10` text.
- Mirrored both light reference palettes in `Sources/Unshifty/ThemePresets.swift`.
- Updated `DESIGN.md` and `ThemeTests` to document and guard the Vapor Light and Berry Light reference pairings.

## Validation
- `swift test --filter ThemeTests` passed: 34 tests, 0 failures.
- `swift test` passed: 99 tests, 0 failures.
- Clean installed-app build/open verification is part of this closeout and will be reported in the final response.

## Known issues / blockers
- No active blocker.
- The six theme palettes have now all been refreshed from provided references.
