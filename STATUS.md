# Status — Unshifty

**Last updated:** 2026-05-10 14:55 AEST
**Last session:** Shipped the 6-theme preset system end-to-end (Theme value type, ThemeManager, EnvironmentKey, 2×3 swatch picker in Preferences, full migration of every red/black-default call site listed in `DESIGN.md`'s Migration map). 92/92 tests pass; signed + notarized + stapled build installed. User manual-verified and queued three follow-ups for next session.

## Current state
- Working branch: `claude/focused-northcutt-63459d` (worktree at `.claude/worktrees/focused-northcutt-63459d`). Worktree is dirty — theme implementation uncommitted. `main` still at `9dd5b56`.
- `swift test` green: **92 tests, 0 failures** (65 prior + 27 new in `Tests/UnshiftyTests/ThemeTests.swift`).
- `~/Applications/Unshifty.app` is signed, notarized (`status: Accepted`), stapled, installed. BuildInfo stamped `claude/focused-northcutt-63459d @ 9dd5b56-dirty (2026-05-10 14:46)`.
- Theme system live: Cmd+, → Theme picker shows 6 presets in a 2×3 grid (3 dark / 3 light). Selection persists via `appearance.themePreset` in UserDefaults; switching a preset resets the prompter background/text to that theme's defaults.
- Six presets shipped: `toxic_dark` (default), `toxic_light`, `forest_dark`, `cobalt_dark`, `vapor_light`, `mono_light`. YAML canonical at `brand/themes/<id>.yaml`; Swift literals mirror in `Sources/Unshifty/ThemePresets.swift`; round-trip tests enforce parity. Every preset clears the contrast pairings table.
- `DESIGN.md` updated: `## Future: theme presets` lifted to `## Theme presets` with locked palette table; Migration map corrected (the original mis-cited `ContentView.swift:260-261` as the Anchor ring — those are the bottom progress bar; the real ring is `TeleprompterViewport.swift:51-52`).

## Recently changed
- New: `Sources/Unshifty/Theme.swift`, `ThemePresets.swift`, `Theme+Environment.swift`, `ThemeManager.swift`, `ThemePickerView.swift`; `Tests/UnshiftyTests/ThemeTests.swift`; six YAMLs under `brand/themes/`.
- Modified: `Appearance.swift` (defaults pull from `Theme.default`), `TeleprompterViewport.swift` (Anchor ring + resize handle on `theme.primary` / `theme.primaryGlow`), `ContentView.swift` (progress bar on theme), `PreferencesSheet.swift` (Theme section at top, sheet 480×560), `UnshiftyApp.swift` (ThemeManager wired to both window + Settings; `onPresetChanged` resets prompter colors), `DESIGN.md` (palette table + corrected Migration map).

## Known issues / blockers
- **User feedback queued for next session** (no functional bugs):
  1. **Off-brand palettes.** `cobalt_dark` (saturated blue) and `vapor_light` (saturated purple) introduce hues outside the canonical 6-color reference (Black Kite, Morning Snow, Amazon Mist, Aqua Mist, Toxic Orange, Garnet). Need redesign to stay inside brand. Forest and Mono survived user review.
  2. **Toxic Light vs Toxic Dark visually identical.** Same hexes; the `mood` flag has nothing to render against because no light-shell layout exists yet. User proposal: differentiate via prompter text color — Toxic Dark uses `primary` (Toxic Orange) text on `ink` for night-mode-friendly reading; Toxic Light keeps paper-on-ink.
  3. **Orbital button icons should follow theme text color** (currently theme-invariant). Discrete mechanical change.
- AnchorContextMenu's per-anchor color picker palette (`AnchorContextMenu.swift:149-168`) now overlaps semantically with themes — needs a future review pass; explicitly out of scope for this iteration.
- Worktree dirty — needs commit/merge before next iteration.
