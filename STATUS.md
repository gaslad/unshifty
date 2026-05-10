# Status — Unshifty

**Last updated:** 2026-05-11 08:59 AEST
**Last session:** Added the Cherry Cola, Cosmos Marble, and Candy Blush theme presets on top of the accepted Opacity keycap state.

## Current state
- `main` contains the current pre-launch native macOS app architecture: SwiftPM executable, SwiftUI/AppKit UI, hand-mirrored theme presets, and local docs as the agent collaboration layer.
- `AGENTS.md` now follows the canonical repo-agent structure and explicitly points design work to `DESIGN.md` as the source of truth.
- `DESIGN.md` documents the current nine preset system, including the corrected preset-color contract, the Toxic Dark, Toxic Light, Forest Dark, Tokyo Night, Vapor Light, Berry Light, Cherry Cola, Cosmos Marble, and Candy Blush reference-image palettes, and the rule that raw color hexes live only in token definition surfaces.
- `docs/VIEWPORT_GEOMETRY.md` remains active as the Anchor geometry standard, not a stale handoff.
- The old rename plan, completed Anchor chrome handoff, unused asset catalog, and unused script-library export helper were removed.

## Recently changed
- Added `cherry_cola`, `cosmos_marble`, and `candy_blush` YAML presets under `brand/themes/`.
- Mirrored those presets in `ThemePresetID`, `Theme.allPresets`, and `ThemePresets.swift`.
- Updated `ThemeTests` with YAML round trips, exact palette assertions, display order, and scoped contrast floors for the new reference pairings.
- Updated `DESIGN.md` and the Theme picker comment for the nine-preset system.
- Preserved the previously accepted Opacity keycap checkpoint on the working branch so the color work does not regress that UI.

## Validation
- `swift test --filter ThemeTests` passed: 40 tests, 0 failures.
- `swift test` passed: 105 tests, 0 failures.
- `./scripts/build-app.sh` was attempted after merging to `main`, but sandboxed SwiftPM could not write `/Users/gaston/.cache/clang/ModuleCache`.
- Unsandboxed rerun was not approved by the automated escalation reviewer because the script can sign/notarize and overwrite `~/Applications/Unshifty.app`.
- Installed-app build/open/About verification was not completed in this session.

## Known issues / blockers
- Installed-app closeout is pending: run `./scripts/build-app.sh` from an unrestricted Terminal context, open `~/Applications/Unshifty.app`, and verify About shows the current clean `main` commit without a `-dirty` suffix.
