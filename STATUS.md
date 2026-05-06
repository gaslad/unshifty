# Status — Unshifty

**Last updated:** 2026-05-06 13:59 AEST
**Last session:** Committed docs marking the live Anchor scroll/rewind geometry check solved, and built unsigned app bundles.

## Current state
- Active branch: `docs-geometry-solved` (worktree-local docs update branch).
- Repo folder is now `/Users/gaston/Projects/unshifty-app`.
- SwiftPM package, executable target, test target, source directory, tests directory, bundle metadata, launcher, icon assets, docs, and brand files now use `Unshifty`.
- Main bundle identifier is now `com.gaston.unshifty`.
- Anchor feature settings now persist under `anchor.*` UserDefaults keys.
- After clearing stale SwiftPM module-cache output from the old repo path, `swift build`, `swift test`, and `./scripts/build-app.sh` pass from the renamed folder.
- Live Anchor scroll/rewind geometry behavior has been visually verified as correct (2026-05-06).
- Latest local build output (unsigned): `dist/Unshifty.app` and `dist/Unshifty Launcher.app`.

## Recently changed
- Commit `3126560` — docs: mark Anchor geometry check solved (update `STATUS.md` / `NEXT.md`).
- Commit `66f12ee` — renamed the app, package, bundle identity, launcher, icons, source/module paths, tests, docs, and Lens feature language/settings to Unshifty/Anchor.
- Commit `a0e392c` — added `brand/BRAND.md` and `brand/UI_BRIEF.md` as tracked repo docs, with the stale `looklens.app` note removed.
- Repo directory moved from `/Users/gaston/Projects/looklens-teleprompter-app` to `/Users/gaston/Projects/unshifty-app`.

## Known issues / blockers
- Developer scripts stored under the previous Application Support folder need a one-time manual copy into the new `Unshifty` folder if they should be kept.
