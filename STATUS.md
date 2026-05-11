# Status — Unshifty

**Last updated:** 2026-05-11 15:06 AEST
**Last session:** Moved the Unshifty signing env-vault schema into project-local Codex tooling config.

## Current state
- `main` contains the current pre-launch native macOS app architecture: SwiftPM executable, SwiftUI/AppKit UI, hand-mirrored theme presets, and local docs as the agent collaboration layer.
- `AGENTS.md` now follows the canonical repo-agent structure and explicitly points design work to `DESIGN.md` as the source of truth.
- `DESIGN.md` documents the current twelve preset system, including the corrected preset-color contract and the three new neutral boring presets.
- `docs/VIEWPORT_GEOMETRY.md` remains active as the Anchor geometry standard, not a stale handoff.
- The Scripts editor now has a local right-click **Clean for Teleprompter Reading** action plus **Copy AI Cleanup Prompt** for external AI/API testing.
- Project-local env-vault signing setup metadata now lives at `.codex/env-vault/unshifty-signing.json`; the target secret file remains `~/.config/unshifty/signing.env`.
- The old rename plan, completed Anchor chrome handoff, unused asset catalog, and unused script-library export helper were removed.

## Recently changed
- Added `.codex/env-vault/unshifty-signing.json` for Unshifty distribution signing credential setup metadata.
- Removed the misplaced untracked copy from `/Users/gaston/Projects/_tools/apps/env-vault/schemas/`.
- Added `TeleprompterScriptFormatter` with a brand-agnostic universal prompt, prompt wrapping delimiters, and a deterministic local cleanup path.
- Added right-click actions to the script body editor: clean the current script in place, or copy the universal AI cleanup prompt plus current script to the clipboard.
- Documented the new right-click cleanup actions in `README.md`.
- Added formatter tests covering brand-agnostic prompt wording, production-notation stripping, pause-cue preservation, and prompt delimiters.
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
- `swift test` passed: 115 tests, 0 failures.
- For the schema move, verified the file exists under `.codex/env-vault/` and no longer exists in `_tools/apps/env-vault/schemas/`.
- Installed-app/manual right-click visual QA was not run for the script cleanup action; this was a non-visual editor behavior change validated through SwiftPM tests.

## Known issues / blockers
- No current implementation blocker is recorded.
- Manual review note: the active local profile has `appearance.themePreset = candy_blush` plus a persisted custom `appearance.backgroundColor`; if the app still appears dark during visual review, switch to another theme and back to Candy Blush in Settings to reset the prompter surface to the corrected pink/yellow defaults.
