# Next — Unshifty

**Add three intentionally plain theme presets: Boring Black, Boring Grey, and Boring White.**

**Intelligence:** Low
**Effort:** Medium
**Best-fit agent:** Codex

## Brief
The next session should add three deliberately boring, low-style presets for users who do not want expressive palettes:

- `boring_black` / Boring Black
- `boring_grey` / Boring Grey
- `boring_white` / Boring White

The implementer may choose the exact colors, but keep them intentionally neutral, restrained, and practical.

## Expected touch points
- `DESIGN.md`
- `brand/themes/*.yaml`
- `Sources/Unshifty/ThemePresets.swift`
- `Tests/UnshiftyTests/ThemeTests.swift`

## Validation
- Run `swift test --filter ThemeTests`.
- Run `swift test`.
- Run `./scripts/build-app.sh --local`.
- Open `/Users/gaston/Applications/Unshifty.app`.
- Verify **Unshifty → About Unshifty** shows the current clean `main` commit without `-dirty`.
- When visually checking the new presets on an existing profile, switch away and back to the target preset so persisted prompter color overrides do not mask the new palette.
