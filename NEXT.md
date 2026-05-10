# Next — Unshifty

**Build the 6-theme preset system: ship `toxic_dark` (default), `toxic_light`, `vapor_light`, `mono_light`, `forest_dark`, `cobalt_dark` as a live-switchable preset picker in Preferences, with persistence, derived-token computation, contrast-checked tests, and zero hardcoded hex literals at the migration-map call sites.**

**Intelligence:** High
**Effort:** High
**Best-fit agent:** Claude Code — multi-file refactor across ~10 Swift sources, three real design tradeoffs to surface and resolve up front, derived-token math, contrast-pairings test coverage, and Preferences UI design. Needs judgment, not mechanical edits.

## Why
`DESIGN.md` (committed at repo root in `49231a9`) defines the canonical token surface and a `## Future: theme presets` contract. Users have no way to switch palettes today — every color is hardcoded in Swift. Building this unblocks the marketing-site visual parity work (same tokens, six presets), and the Preferences picker is the user-facing payoff. `toxic_dark` matches today's app, so shipping the system without changing the default keeps the visual regression surface small.

## How to start
- Read `DESIGN.md` end-to-end before writing code. Three sections matter most: the YAML front matter (canonical token surface), `## Future: theme presets` (preset contract), `## Migration map (current code → tokens)` (exact call sites to replace).
- **Surface the three tradeoffs to the user before writing any code.** They are real decisions, not rhetorical: (a) prompter background under light themes — recommend prompter stays on `ink` while only the shell flips; (b) where YAML presets live at runtime — build-time codegen vs. runtime parse vs. hand-written Swift literals; (c) theme picker UI — 2×3 grid of swatches grouped by mood vs. list with divider vs. segmented + grid.
- Run `git status --short` and `./scripts/prune-worktrees.sh` first; resolve anything flagged before editing.
- Persistence pattern: `Sources/Unshifty/Persistence.swift` + `AnchorSettings.swift` (load/bind/Keys idiom). Use key `appearance.themePreset`.
- Tests directory: `Tests/UnshiftyTests/` — `AppearanceTests.swift` and `AnchorLimitsTests.swift` are good shape references for the new theme tests.
- Don't touch `AnchorContextMenu.swift`'s per-anchor color picker — those are per-anchor user overrides, not themes.

## Done when
- Picking any of the 6 themes in Preferences → Theme re-skins the app shell instantly; selection persists across launches.
- All six presets satisfy the contrast pairings table in `DESIGN.md`, asserted programmatically.
- Zero hardcoded hex literals remain at the call sites listed in `DESIGN.md`'s Migration map; every replaced call site reads `theme.<token>`.
- `swift test` green, including new YAML round-trip / derived-token / contrast tests; existing 65 tests still pass.
- `./scripts/build-app.sh` produces a clean signed + notarized + stapled build.
- `DESIGN.md`'s `## Future: theme presets` section lifted out of "Future", names the six locked palettes with hex values, and identifies `toxic_dark` as the default.

## Cold-start brief (paste verbatim to begin)

```
Build the 6-theme preset system for Unshifty: ship `toxic_dark` (default), `toxic_light`, `vapor_light`, `mono_light`, `forest_dark`, `cobalt_dark` as a live-switchable preset picker in Preferences, with persistence, derived-token computation, contrast-checked tests, and zero hardcoded hex literals at the migration-map call sites.

Context:
- Repo: /Users/gaston/Projects/unshifty-app
- Worktree: clean on `main` at `49231a9`. Only `?? .claude/worktrees/` untracked. Run `git status --short` and `./scripts/prune-worktrees.sh`; resolve anything flagged before editing.
- Source of truth: `DESIGN.md` at the repo root (696 lines, just landed). Read it in full before any code. Three sections matter most:
  - The YAML front matter — the canonical token surface.
  - `## Future: theme presets` — the contract a preset must obey.
  - `## Migration map (current code → tokens)` — exact lines in Swift currently holding hardcoded colors that must move behind a `theme.<token>` indirection.
- Prior state: anchor chrome (⌒-shape orbit + Lock fix + tortoise/rabbit Speed + double-click float) shipped in `309353b` and `7f763f6`. App is signed/notarized/launch-verified. swift test green at 65/0.
- Persistence pattern reference: `Sources/Unshifty/Persistence.swift` + `Sources/Unshifty/AnchorSettings.swift` (load/bind/Keys idiom). Use key `appearance.themePreset`.

Task:
1. Read `DESIGN.md` end-to-end.
2. Surface the three tradeoff decisions to the user BEFORE writing code:
   (a) Prompter background under light themes — does the prompter view itself become light-on-dark-text under `toxic_light`/`vapor_light`/`mono_light`, or does the prompter stay on the theme's `ink` (recommended) while only the shell flips? Recommend with reasoning, then confirm.
   (b) Where YAML presets live at runtime — build-time codegen from `brand/themes/*.yaml`, runtime parsing on launch, or hand-written Swift literals that `DESIGN.md` mirrors? Pick one with reasoning.
   (c) Theme picker UI — six swatches in a 2×3 grid grouped by mood, single list with mood divider, or segmented + grid? Recommend with a short sketch.
3. Lock hex values for the 5 non-default presets (`toxic_light`, `vapor_light`, `mono_light`, `forest_dark`, `cobalt_dark`). Run contrast checks against the pairings table in `DESIGN.md` and surface them. Don't ship a preset that fails contrast.
4. Lay out the file structure: where `Theme.swift` and `ThemeManager` live, how YAML reaches Swift at runtime, where `EnvironmentKey(\.theme)` is defined.
5. Implement deliverables (in order):
   - `brand/themes/<name>.yaml` for all six presets — `name:`, `mood: light | dark`, and a `colors:` block. Nothing else.
   - `Theme` value type + `ThemeManager` (`@Observable` or `ObservableObject`) publishing the active theme. Persist `appearance.themePreset` via the existing `Persistence` pattern.
   - SwiftUI `EnvironmentKey` exposing `\.theme`.
   - Replace every hardcoded color call site listed in `DESIGN.md`'s Migration map with `theme.<token>`. No new hex literals in Swift source.
   - Preferences → Theme section in `PreferencesSheet.swift`. Live preview, instant apply.
6. Tests in `Tests/UnshiftyTests/`:
   - YAML round-trip per preset.
   - Derived-token computation correctness (`text-on-ink`, mutes, semantic, borders, overlay derived from brand tokens).
   - Contrast assertions for every preset against the pairings table.
   - Update `AppearanceTests.swift` for any default-value changes.
7. Update `DESIGN.md`'s `## Future: theme presets` section: lift out of "Future", name the six locked palettes with hex values, identify `toxic_dark` as the default.
8. Run `swift test` (must stay green, 65 + new). Then `./scripts/build-app.sh` (must produce a clean signed + notarized + stapled build, installed to `~/Applications/Unshifty.app`).

Acceptance criteria:
- Picking any of the 6 themes in Preferences re-skins the app shell instantly.
- Selection persists across launches.
- Every preset satisfies the contrast pairings table in `DESIGN.md`.
- Zero hardcoded hex literals remain at the call sites listed in the Migration map.
- `swift test` passes including new theme tests.
- `./scripts/build-app.sh` produces a clean signed build.

Constraints:
- A preset overrides only the brand color tokens (`ink`, `ink-deep`, `paper`, `paper-mist`, `primary`, `primary-hover`, `primary-pressed`, `primary-glow`, `secondary`, `garnet`). Typography, spacing, rounded, motion, elevation are theme-invariant.
- Derived tokens (`text-on-ink`, `text-on-paper`, mutes, semantic, borders, overlay) are computed from the brand tokens by the same rules `DESIGN.md` uses for the default — don't hand-author them per preset.
- The Anchor ring always resolves to `primary`. The glow always resolves to `primary-glow`.
- Don't change typography, spacing, rounded, motion, or elevation tokens.
- Don't change the prompter's behavior (Anchor circle, fade, orbital buttons, monospace centered text).
- Don't touch `AnchorContextMenu.swift`'s per-anchor color picker — those are per-anchor user overrides, not themes.
- Don't ship a preset that fails the contrast table.
- Don't hardcode hex values in Swift source.
```
