# Status — Unshifty

**Last updated:** 2026-05-11 15:55 AEST
**Last session:** Adjusted the inline editor Clean button position and label contrast.

## Current state
- `main` contains the current pre-launch native macOS app architecture: SwiftPM executable, SwiftUI/AppKit UI, hand-mirrored theme presets, and local docs as the agent collaboration layer.
- `AGENTS.md` now follows the canonical repo-agent structure and explicitly points design work to `DESIGN.md` as the source of truth.
- `DESIGN.md` documents the current twelve preset system, including the corrected preset-color contract and the three new neutral boring presets.
- `docs/VIEWPORT_GEOMETRY.md` remains active as the Anchor geometry standard, not a stale handoff.
- The Scripts editor now exposes visible **Clean for Teleprompter Reading** and **Copy AI Cleanup Prompt** controls above the script body, with the older right-click path still present as a secondary surface.
- The main teleprompter inline editor now shows a top-right **Clean** button when the user double-clicks the active script inside the anchor; the button sits 50pt farther right, uses a dark label for contrast, uses the design-system primary button states, presses visibly, and shows a quick scan overlay while cleanup runs.
- The teleprompter formatter now handles transcript-style inputs better by stripping timestamp chunks, dropping `Video:` / `Source:` metadata, preserving pause cues, and merging transcript fragments back into sentence lines.
- Project-local env-vault signing setup metadata now lives at `.codex/env-vault/unshifty-signing.json`; the target secret file remains `~/.config/unshifty/signing.env`.
- The old rename plan, completed Anchor chrome handoff, unused asset catalog, and unused script-library export helper were removed.

## Recently changed
- Moved the inline editor **Clean** button 50pt farther right from its previous top-right inset.
- Changed the inline editor **Clean** button label from the light paper token to the dark ink token for stronger contrast against the primary fill.
- Refined the inline editor **Clean** button in `TeleprompterViewport` from a default bordered icon button into a text-only design-system primary action.
- Added hover, pressed, disabled/cleaning state styling using the active `Theme` tokens (`primary`, `primaryHover`, `primaryPressed`, `primaryGlow`, `paper`).
- Added a short reduced-motion-aware scan overlay across the inline editor during cleanup so the action visibly does work even when the formatter returns quickly.
- Added `.codex/env-vault/unshifty-signing.json` for Unshifty distribution signing credential setup metadata.
- Removed the misplaced untracked copy from `/Users/gaston/Projects/_tools/apps/env-vault/schemas/`.
- Added an inline-editor **Clean** button in `TeleprompterViewport` that reuses `TeleprompterScriptFormatter` against the active script.
- Documented the double-click inline editor cleanup path in `README.md`.
- Upgraded `TeleprompterScriptFormatter` to treat long transcripts as transcript inputs instead of plain markdown.
- Added sentence-level reconstruction using `NaturalLanguage` so adjacent timestamp fragments collapse into readable teleprompter lines.
- Added transcript-specific formatter tests covering metadata stripping, timestamp removal, chunk merging, and pause-cue preservation.
- Moved the script cleanup actions out of the hidden `TextEditor` right-click dependency and into visible editor buttons above the body field.
- Reworded `README.md` so the documented path matches the visible editor actions instead of telling users to right-click.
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
- `swift test` passed after the inline Clean button position/contrast follow-up: 117 tests, 0 failures.
- `./scripts/build-app.sh --local` passed after the prior styling pass and installed the updated app to `/Users/gaston/Applications/Unshifty.app`; rerun after this follow-up is pending until commit.
- For the schema move, verified the file exists under `.codex/env-vault/` and no longer exists in `_tools/apps/env-vault/schemas/`.
- Manual visual confirmation of the refined inline **Clean** button and scan animation is still pending from the human in the rebuilt app.

## Known issues / blockers
- No current implementation blocker is recorded.
- Manual review note: the active local profile has `appearance.themePreset = candy_blush` plus a persisted custom `appearance.backgroundColor`; if the app still appears dark during visual review, switch to another theme and back to Candy Blush in Settings to reset the prompter surface to the corrected pink/yellow defaults.
