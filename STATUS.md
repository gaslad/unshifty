# Status — Unshifty

**Last updated:** 2026-05-11 13:37 AEST
**Last session:** Captured build/theme verification learnings and queued the next plain-preset task.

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
- Made `./scripts/build-app.sh` local-only by default, with explicit `--signed` and `--release` modes for signing/notarization.
- Forced SwiftPM to use a project-local module cache during the build and refreshed the git index before stamping BuildInfo so clean builds do not show a stale `-dirty` suffix.
- Added the project-local `.codex/environments/environment.toml` Run action intentionally; it now runs `./scripts/build-app.sh --local` and opens the installed app.
- Added durable learnings for the local-only installed-app verification path and the persisted theme color override behavior.
- Queued the next task: add Boring Black, Boring Grey, and Boring White presets.

## Validation
- `swift test --filter ThemeTests` passed: 40 tests, 0 failures.
- `swift test` passed: 105 tests, 0 failures.
- `bash -n scripts/build-app.sh` passed.
- `./scripts/build-app.sh --help` passed.
- `git diff --check` passed before commit.
- `./scripts/build-app.sh --local` passed from the local-only path and installed `/Users/gaston/Applications/Unshifty.app`.
- Opened the installed app and verified **Unshifty → About Unshifty** shows a clean `main` build stamp with no `-dirty` suffix.
- `git status --short` was empty after installed-app verification.

## Known issues / blockers
- No current implementation blocker is recorded.
- Manual review note: the active local profile has `appearance.themePreset = candy_blush` plus a persisted custom `appearance.backgroundColor`; if the app still appears dark during visual review, switch to another theme and back to Candy Blush in Settings to reset the prompter surface to the corrected pink/yellow defaults.
- Next implementation task is recorded in `NEXT.md`.
