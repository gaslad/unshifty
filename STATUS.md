# Status — Unshifty

**Last updated:** 2026-05-11 13:48 AEST
**Last session:** Added Boring Black, Boring Grey, and Boring White preset themes across YAML, Swift, tests, and design spec.

## Current state
- `main` contains the current pre-launch native macOS app architecture: SwiftPM executable, SwiftUI/AppKit UI, hand-mirrored theme presets, and local docs as the agent collaboration layer.
- `AGENTS.md` now follows the canonical repo-agent structure and explicitly points design work to `DESIGN.md` as the source of truth.
- `DESIGN.md` documents the current twelve preset system, including the corrected preset-color contract and the three new neutral boring presets.
- `docs/VIEWPORT_GEOMETRY.md` remains active as the Anchor geometry standard, not a stale handoff.
- The old rename plan, completed Anchor chrome handoff, unused asset catalog, and unused script-library export helper were removed.

## Recently changed
- Redid `candy_blush` so the prompter background is the reference pink `#ED7ABD` and the prompter text/ring color is the reference yellow `#FFE7C0`.
- Updated `brand/themes/candy_blush.yaml`, `ThemePresets.swift`, `ThemeTests`, and `DESIGN.md` together.
- Kept the lower-contrast pink/yellow pairing as a scoped visual-reference exception in `ThemeTests` and `DESIGN.md`; other theme contrast guards remain unchanged.
- Checkpointed the pre-existing untracked `.codex/environments/environment.toml` on `codex/dirty-checkpoint-2026-05-11-1129` before editing.
- Made `./scripts/build-app.sh` local-only by default, with explicit `--signed` and `--release` modes for signing/notarization.
- Forced SwiftPM to use a project-local module cache during the build and refreshed the git index before stamping BuildInfo so clean builds do not show a stale `-dirty` suffix.
- Added the project-local `.codex/environments/environment.toml` Run action intentionally; it now runs `./scripts/build-app.sh --local` and opens the installed app.
- Added `boring_black`, `boring_grey`, and `boring_white` under `brand/themes/` with neutral monochrome palettes and explicit prompter mappings.
- Wired the three presets into `ThemePresetID`, `Theme.allPresets`, `Theme.preset(_:)`, and `ThemePresets`.
- Expanded `ThemeTests` with YAML round-trip coverage, palette assertions, and display-order assertions for all twelve presets.
- Updated `DESIGN.md` from nine to twelve locked presets, including the three new boring entries in the palette table and contrast notes.

## Validation
- `swift test --filter ThemeTests` passed: 46 tests, 0 failures.
- `swift test` passed: 111 tests, 0 failures.
- `./scripts/build-app.sh --local` passed after elevated install and wrote `/Users/gaston/Applications/Unshifty.app`.
- Pre-commit build stamp check showed `main @ 34d1398-dirty`, expected while preset edits are uncommitted.

## Known issues / blockers
- No current implementation blocker is recorded.
- Manual review note: the active local profile has `appearance.themePreset = candy_blush` plus a persisted custom `appearance.backgroundColor`; if the app still appears dark during visual review, switch to another theme and back to Candy Blush in Settings to reset the prompter surface to the corrected pink/yellow defaults.
- Final clean-stamp installed-app verification remains to be rerun after committing this preset set.
