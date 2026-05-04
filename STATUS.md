# Status — Unshifty

**Last updated:** 2026-05-05 09:25 AEST
**Last session:** Completed the repo-folder follow-up after the pre-launch Unshifty rename and added the brand docs to git.

## Current state
- Active branch: `main`.
- Repo folder is now `/Users/gaston/Projects/unshifty-app`.
- SwiftPM package, executable target, test target, source directory, tests directory, bundle metadata, launcher, icon assets, docs, and brand files now use `Unshifty`.
- Main bundle identifier is now `com.gaston.unshifty`.
- Anchor feature settings now persist under `anchor.*` UserDefaults keys.
- After clearing stale SwiftPM module-cache output from the old repo path, `swift build`, `swift test`, and `./scripts/build-app.sh` pass from the renamed folder.

## Recently changed
- Commit `66f12ee` — renamed the app, package, bundle identity, launcher, icons, source/module paths, tests, docs, and Lens feature language/settings to Unshifty/Anchor.
- Commit `a0e392c` — added `brand/BRAND.md` and `brand/UI_BRIEF.md` as tracked repo docs, with the stale `looklens.app` note removed.
- Repo directory moved from `/Users/gaston/Projects/looklens-teleprompter-app` to `/Users/gaston/Projects/unshifty-app`.

## Known issues / blockers
- Existing scroll/rewind geometry behavior still needs a separate live visual pass; the rename work intentionally stayed scoped to naming, bundle identity, repo path, and docs.
- Developer scripts stored under the previous Application Support folder need a one-time manual copy into the new `Unshifty` folder if they should be kept.
