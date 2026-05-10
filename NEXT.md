# Next — Unshifty

**Wait for the next theme palette brief before starting new implementation.**

**Intelligence:** Low
**Effort:** Low
**Best-fit agent:** Claude Code or Codex — no implementation is pending; the next session should start from the next selected theme once it exists.

## Why
Toxic Dark, Toxic Light, Forest Dark, and Tokyo Night have been updated from their provided reference images. The remaining palettes should be refreshed one at a time, and the next theme/reference has not been provided yet.

## How to start
- Read `AGENTS.md`, `STATUS.md`, `NEXT.md`, `DESIGN.md`, `brand/themes/<selected-theme>.yaml`, `Sources/Unshifty/ThemePresets.swift`, and `Tests/UnshiftyTests/ThemeTests.swift`.
- Treat `DESIGN.md` as the source of truth for visual design changes.
- Update only the selected theme's YAML/Swift preset/design notes/tests; do not modify other theme palettes in the same step.
- Run `swift test --filter ThemeTests`, then full `swift test`.
- Make sure the change is on `main`, run `./scripts/build-app.sh`, and launch `~/Applications/Unshifty.app` so the updated theme is visible immediately.

## Done when
- The next selected theme has a distinct palette, mirrored between YAML and Swift.
- Contrast tests pass and any exact-palette guard is updated for that theme.
- The rebuilt installed app is open for visual review.
- About shows the current `main @ shorthash` build and `git status --short` is clean.
- `STATUS.md`, `NEXT.md`, and `_ACTIVITY.log` reflect the outcome.
