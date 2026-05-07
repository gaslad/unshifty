# Status — Unshifty

**Last updated:** 2026-05-07 20:58 AEST
**Last session:** Integrated the remaining Unshifty cleanup from the detached automation worktree without regressing the completed Anchor geometry handoff.

## Current state
- Active branch: `main`; repo is `/Users/gaston/Projects/unshifty-app`.
- The live Anchor scroll/rewind geometry behavior is verified as correct (2026-05-06) and documented in `docs/VIEWPORT_GEOMETRY.md`.
- Anchor viewport defaults are locked at 90% reset start and 30% end tail target, with wrapped-height fallback plus live measurement for long scripts.
- Anchor visual layers now keep fade, text warp, and Metal optic effects separate from scroll geometry.
- Packaging now builds a single unsigned `dist/Unshifty.app`; `default.metallib` is bundled and the app binary verifies as `arm64`.
- Agent instructions now live at `AGENTS.md`; reusable user skills remain canonical at `/Users/gaston/Projects/Skills/`.

## Recently changed
- Checkpointed source, tests, resources, scripts, docs, and handoff files for the Unshifty/Anchor work.
- Removed the separate launcher app path from build/docs and kept `dist/Unshifty.app` as the single Dock app.
- Ran `swift test` successfully on 2026-05-06: 65 tests, 0 failures.
- Ran `./scripts/build-app.sh` successfully on 2026-05-06; signing was skipped because `DEVELOPER_ID_APPLICATION` is not set.
- Renamed the empty entitlements file from `Resources/Teleprompter.entitlements` to `Resources/Unshifty.entitlements` and updated build/docs references.
- Added root `AGENTS.md` for project-specific agent rules and validation commands.
- Ran `swift test` successfully on 2026-05-07: 65 tests, 0 failures.
- Ran `./scripts/build-app.sh` successfully on 2026-05-07; signing was skipped because `DEVELOPER_ID_APPLICATION` is not set.

## Known issues / blockers
- None for the current Anchor geometry, optics, resize, and packaging checkpoint.
- Distribution remains unsigned until Developer ID signing/notarization credentials are configured.
