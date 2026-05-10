# Status — Unshifty

**Last updated:** 2026-05-10 22:02 AEST
**Last session:** Wrapped the theme-palette pass and queued the next UI task: add an Opacity button opposite Themes.

## Current state
- `main` contains the current pre-launch native macOS app architecture: SwiftPM executable, SwiftUI/AppKit UI, hand-mirrored theme presets, and local docs as the agent collaboration layer.
- `AGENTS.md` now follows the canonical repo-agent structure and explicitly points design work to `DESIGN.md` as the source of truth.
- `DESIGN.md` documents the current six preset system, including the corrected preset-color contract, the Toxic Dark, Toxic Light, Forest Dark, Tokyo Night, Vapor Light, and Berry Light reference-image palettes, and the rule that raw color hexes live only in token definition surfaces.
- `docs/VIEWPORT_GEOMETRY.md` remains active as the Anchor geometry standard, not a stale handoff.
- The old rename plan, completed Anchor chrome handoff, unused asset catalog, and unused script-library export helper were removed.

## Recently changed
- Updated `brand/themes/cobalt_dark.yaml` so Tokyo Night uses Void black `#100101` as `ink` / prompter background and red `#FF0033` as `primary` / prompter text.
- Mirrored the Tokyo Night reference palette in `Sources/Unshifty/ThemePresets.swift`.
- Updated `DESIGN.md` and `ThemeTests` to document and guard the revised Tokyo Night reference pairing.
- Added a handoff-only next task to implement an Opacity button opposite the Themes button.

## Validation
- `swift test --filter ThemeTests` passed: 34 tests, 0 failures.
- `swift test` passed: 99 tests, 0 failures.
- Clean installed-app build/open verification is part of this closeout and will be reported in the final response.

## Known issues / blockers
- No active blocker.
- The six theme palettes have now all been refreshed from provided references.
- Next implementation task is queued in `NEXT.md`.
