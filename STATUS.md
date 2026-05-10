# Status — Unshifty

**Last updated:** 2026-05-11 08:37 AEST
**Last session:** Manual QA confirmed the opposite-side Opacity keycap behavior looks good in the installed app.

## Current state
- `main` contains the current pre-launch native macOS app architecture: SwiftPM executable, SwiftUI/AppKit UI, hand-mirrored theme presets, and local docs as the agent collaboration layer.
- `AGENTS.md` now follows the canonical repo-agent structure and explicitly points design work to `DESIGN.md` as the source of truth.
- `DESIGN.md` documents the current six preset system, including the corrected preset-color contract, the Toxic Dark, Toxic Light, Forest Dark, Tokyo Night, Vapor Light, and Berry Light reference-image palettes, and the rule that raw color hexes live only in token definition surfaces.
- `docs/VIEWPORT_GEOMETRY.md` remains active as the Anchor geometry standard, not a stale handoff.
- The old rename plan, completed Anchor chrome handoff, unused asset catalog, and unused script-library export helper were removed.

## Recently changed
- Added a demoted Opacity keycap opposite the Themes keycap in `Sources/Unshifty/EdgeChromeOverlay.swift` (angle `0°` vs Themes at `180°`).
- Wired tap behavior to cycle `appearance.backgroundOpacity` in 10% decrements with wrap (`100% -> 90% -> … -> 20% -> 100%`) to preserve readability on transparent backgrounds.
- Added live help/accessibility labels that expose the current opacity percentage.
- Rebuilt, signed, notarized, stapled, installed, and launched `~/Applications/Unshifty.app` via `./scripts/build-app.sh`.

## Validation
- `swift test` passed: 99 tests, 0 failures.
- `./scripts/build-app.sh` passed end-to-end (sign, notarize accepted, staple, install to `~/Applications/Unshifty.app`).
- Installed app launched with `open /Users/gaston/Applications/Unshifty.app`.
- Human manual QA completed on 2026-05-11: edge-chrome Opacity control accepted.

## Known issues / blockers
- No active blocker.
