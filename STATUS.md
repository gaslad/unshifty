# Status — Unshifty

**Last updated:** 2026-05-10 16:15 AEST
**Last session:** Cleared the v0.1 launch blocker (Gatekeeper live-test passed cleanly with simulated Safari quarantine), then knocked out two queued theme-touched follow-ups: orbital chrome icons now follow `theme.textOnInk` with active-glow on `theme.primary`, and a new paintpalette button on the orbit cycles through all 6 presets.

## Current state
- Working branch: `claude/zealous-antonelli-f59f90` (rebased on `claude/focused-northcutt-63459d` at `03238fb feat: 6-theme preset system + brand-palette redesign`). `main` still at `9dd5b56` — preset system + redesign + chrome polish all unmerged.
- Worktree: dirty with 2 uncommitted files (chrome polish from this session). `git status --short`: `M Sources/Unshifty/EdgeChromeOverlay.swift`, `M Sources/Unshifty/KeycapButton.swift`. Total +69/-9.
- `swift test` green: **93 tests, 0 failures** (28 in `ThemeTests.swift` including `testContrast_promptTextVsPromptBackground`).
- `~/Applications/Unshifty.app` is signed (AWAKEN STUDIOS NF83JA9W26), notarized (`Accepted`, submission `7ab2bf43`), stapled, installed. Stamped today at 16:14.
- **Gatekeeper: clean pass.** `spctl --assess` returns `accepted, source=Notarized Developer ID` even with simulated Safari quarantine attribute. New users will get the standard "downloaded from internet" dialog, not the scary "unidentified developer" one. v0.1 launch blocker cleared.
- Theme-aware orbit chrome live: Lock, Float, Speed pair, Font pair, and Reset render icons in `theme.textOnInk` (paper) and active glow in `theme.primary`. Ember play hero left intentionally untouched (brand-action signal). New theme-cycle button at angle 180° (paintpalette icon, demoted size 44) cycles through `Theme.allPresets` order on tap.

## Recently changed
- Modified: `Sources/Unshifty/KeycapButton.swift` — added optional `iconTint`/`glowTint` overrides to `KeycapButton`, `KeycapSegmentedPair`, and the `KeycapBtn` factory; default behavior unchanged when nil.
- Modified: `Sources/Unshifty/EdgeChromeOverlay.swift` — pulled in `@EnvironmentObject ThemeManager` and `@Environment(\.theme)`; wired theme overrides on the 5 matte-tone orbital buttons; added `themeButton` view + `cycleTheme()` helper; added theme button at angle 180° in the corners ZStack.

## Known issues / blockers
- Worktree dirty — chrome polish needs to be committed before a clean v0.1 cut.
- `claude/focused-northcutt-63459d` and `claude/zealous-antonelli-f59f90` both unmerged. `main` doesn't yet contain the preset system, palette redesign, or chrome polish. Need a branch-strategy decision: single squashed PR, or two commits (preset system, then chrome polish).
- **AnchorContextMenu revamp deferred** — genuine design pass needed (menu hierarchy, swatch UI, reset semantics for per-anchor overrides vs theme defaults). Not safe to freelance autonomously. See `Sources/Unshifty/AnchorContextMenu.swift:149-168` for the hardcoded per-anchor color palette that overlaps semantically with themes.
- Theme button placement at angle 180° is deliberately asymmetric (no mirror at angle 0°). Visually breaks the perfect ⌒-arc symmetry — user may want to relocate or balance with another control. Easy to revisit.
