# Status — Unshifty

**Last updated:** 2026-05-11 11:32 AEST
**Last session:** Redid Candy Blush to use the reference pink prompter background with yellow text.

## Current state
- `main` contains the current pre-launch native macOS app architecture: SwiftPM executable, SwiftUI/AppKit UI, hand-mirrored theme presets, and local docs as the agent collaboration layer.
- `AGENTS.md` now follows the canonical repo-agent structure and explicitly points design work to `DESIGN.md` as the source of truth.
- `DESIGN.md` documents the current nine preset system, including the corrected preset-color contract, the Toxic Dark, Toxic Light, Forest Dark, Tokyo Night, Vapor Light, Berry Light, Cherry Cola, Cosmos Marble, and Candy Blush reference-image palettes, and the rule that raw color hexes live only in token definition surfaces.
- `docs/VIEWPORT_GEOMETRY.md` remains active as the Anchor geometry standard, not a stale handoff.
- The old rename plan, completed Anchor chrome handoff, unused asset catalog, and unused script-library export helper were removed.

## Recently changed
- Redid `candy_blush` so the prompter background is the reference pink `#ED7ABD` and the prompter text/ring color is the reference yellow `#FFE7C0`.
- Updated `brand/themes/candy_blush.yaml`, `ThemePresets.swift`, `ThemeTests`, and `DESIGN.md` together.
- Kept the lower-contrast pink/yellow pairing as a scoped visual-reference exception in `ThemeTests` and `DESIGN.md`; other theme contrast guards remain unchanged.
- Checkpointed the pre-existing untracked `.codex/environments/environment.toml` on `codex/dirty-checkpoint-2026-05-11-1129` before editing.

## Validation
- `swift test --filter ThemeTests` passed: 40 tests, 0 failures.
- `swift test` passed: 105 tests, 0 failures.
- `./scripts/build-app.sh` was attempted after merging to `main`, but sandboxed SwiftPM could not write `/Users/gaston/.cache/clang/ModuleCache`.
- Unsandboxed rerun was not approved by the automated escalation reviewer because the script can sign/notarize and overwrite `~/Applications/Unshifty.app`.
- Installed-app build/open/About verification remains pending for the latest Candy Blush correction.

## Known issues / blockers
- Installed-app closeout is pending: after this branch is merged to `main`, run `./scripts/build-app.sh` from an unrestricted Terminal context, open `~/Applications/Unshifty.app`, and verify About shows the current clean `main` commit without a `-dirty` suffix.
