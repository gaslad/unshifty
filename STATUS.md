# Status — Unshifty

**Last updated:** 2026-05-10 19:45 AEST
**Last session:** Completed a conservative repo hygiene pass: stale resources/docs removed, agent guidance rebuilt, design/viewport standards clarified, and validation rerun.

## Current state
- `main` contains the current pre-launch native macOS app architecture: SwiftPM executable, SwiftUI/AppKit UI, hand-mirrored theme presets, and local docs as the agent collaboration layer.
- `AGENTS.md` now follows the canonical repo-agent structure and explicitly points design work to `DESIGN.md` as the source of truth.
- `DESIGN.md` documents the current six preset system, including the corrected preset-color contract and the rule that raw color hexes live only in token definition surfaces.
- `docs/VIEWPORT_GEOMETRY.md` remains active as the Anchor geometry standard, not a stale handoff.
- The old rename plan, completed Anchor chrome handoff, unused asset catalog, and unused script-library export helper were removed.

## Recently changed
- Removed stale docs: `docs/RENAME_TO_UNSHIFTY.md` and `docs/ANCHOR_BUTTONS_HANDOFF.md`.
- Removed unused SwiftPM resources and the `.process("Resources")` target declaration.
- Removed unused `ScriptLibrary.exportCurrentScript(to:)`; export remains handled by `ScriptEditorView.exportScript(_:)`.
- Updated `LEARNINGS.md` references so deleted handoff docs are no longer treated as active entrypoints.
- Verified no external SwiftPM dependencies are currently required.

## Validation
- `swift test` passed: 93 tests, 0 failures.
- `swift build -c release --arch arm64` passed earlier in the cleanup.
- `./scripts/build-app.sh` passed unsigned after clearing signing environment variables; the installed app executable was verified as Apple Silicon.

## Known issues / blockers
- No active blocker.
- No product implementation task is queued. Future work should start from a fresh brief and preserve the current standards/docs boundaries.
