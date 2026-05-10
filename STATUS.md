# Status — Unshifty

**Last updated:** 2026-05-10 21:00 AEST
**Last session:** Corrected Tokyo Night to match the reference direction: Bright Red Plus background with dark burgundy text, and tightened the clean-closeout rule.

## Current state
- `main` contains the current pre-launch native macOS app architecture: SwiftPM executable, SwiftUI/AppKit UI, hand-mirrored theme presets, and local docs as the agent collaboration layer.
- `AGENTS.md` now follows the canonical repo-agent structure and explicitly points design work to `DESIGN.md` as the source of truth.
- `DESIGN.md` documents the current six preset system, including the corrected preset-color contract, the Toxic Dark and Tokyo Night reference-image palettes, and the rule that raw color hexes live only in token definition surfaces.
- `docs/VIEWPORT_GEOMETRY.md` remains active as the Anchor geometry standard, not a stale handoff.
- The old rename plan, completed Anchor chrome handoff, unused asset catalog, and unused script-library export helper were removed.

## Recently changed
- Corrected Tokyo Night's prompter surface: `primary` Bright Red Plus `#F92424` is now the background and dark burgundy `ink` `#330414` is the text.
- Updated `brand/themes/cobalt_dark.yaml`, `Sources/Unshifty/ThemePresets.swift`, `DESIGN.md`, and `ThemeTests` so YAML can declare `prompter.background: primary`.
- Updated `AGENTS.md` and `NEXT.md` so future visual changes default to landing on `main`, rebuilding/opening the installed app, verifying About, and ending with a clean git status.

## Validation
- `swift test --filter ThemeTests` passed: 30 tests, 0 failures.
- `swift test` passed: 95 tests, 0 failures.
- `./scripts/build-app.sh` passed from clean `main`; installed app launched.
- Installed app binary stamp verified as `main @ dbef9bf (2026-05-10 21:00)` before this final status-only record update.

## Known issues / blockers
- No active blocker.
- Remaining theme palettes still need distinct refreshes later, one at a time, with a fresh brief/reference per theme.
