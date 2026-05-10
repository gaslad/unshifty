# Next — Unshifty

**Redesign the four non-Toxic preset palettes (`forest_dark`, `cobalt_dark`, `vapor_light`, `mono_light`) to stay inside the canonical 6-color brand reference, and differentiate `toxic_dark` from `toxic_light` by giving Toxic Dark a `primary`-colored prompter text (orange-on-ink, night-mode friendly) while Toxic Light keeps paper-on-ink.**

**Intelligence:** High
**Effort:** Medium
**Best-fit agent:** Claude Code — design judgment across visual coherence, contrast, and brand fidelity; needs to see and reason about palettes side-by-side, not mechanically apply a spec.

## Why
User manual-verified the just-shipped theme system and flagged that the four extrapolated presets pull in hues (saturated cobalt blue, vapor purple) that don't exist anywhere in the canonical brand reference card (Black Kite, Morning Snow, Amazon Mist, Aqua Mist, Toxic Orange, Garnet). The brand promise is "one palette, applied everywhere"; introducing alien hues undermines that. The Toxic L/D pair shipped identical because the `mood` flag has no light-shell layout to render against — the user's orange-text-on-ink suggestion turns Toxic Dark into a deliberate night-reading mode and gives the pair a real reason to coexist. Both fixes block any user-facing screenshot work since the picker is the most visually salient surface in Preferences.

## How to start
- Read `DESIGN.md`'s `## Theme presets` section (just rewritten) and the `## Colors` brand neutrals + accents tables to lock the canonical 6-color set in mind.
- Look at the current locked palettes in `Sources/Unshifty/ThemePresets.swift` (lines for each preset) and the YAML mirrors in `brand/themes/`.
- Visually inspect the picker: open Preferences (Cmd+,) in `~/Applications/Unshifty.app` to see the four presets that need rework next to each other.
- Brand constraint: the four non-Toxic presets should be **rearrangements of the canonical palette**, not new hues. Ideas to weigh: a Garnet-leaning dark (`primary = garnet` on ink-deep, prompter on ink), a deep-Aqua dark (`primary = secondary-deep` from DESIGN.md), a paper-mist-dominant light, a `mono_light` variant that already works. Forest may be acceptable as-is — confirm with user.
- Contrast: every revised palette must still clear `text-on-ink vs ink ≥ 7`, `text-on-paper vs paper ≥ 7`, `ink vs primary ≥ 4.5`, `paper vs primary ≥ 2.7`, `text-on-ink vs garnet ≥ 4.5`, `secondary vs ink ≥ 4.5`. The existing `/tmp/contrast.py` script computes WCAG ratios — reuse it before locking values.
- Toxic Dark differentiation: in `ThemePresets.swift`, change `toxicDark.promptText` from `paper` to `primary` (Toxic Orange `#FF6037`). Update the YAML `prompter.text` field to a token reference — extend the YAML schema if needed (currently only `text-on-ink` / `text-on-paper` are accepted; may need to allow `primary`).
- Update the `text-on-ink vs ink` contrast test for the new toxicDark prompter pairing — Toxic Orange on Black Kite measures **5.16:1** (AA, not AAA). The test threshold for the prompter-text-vs-prompter-background pairing should be relaxed to AA (≥4.5) for `toxic_dark` only, with a comment explaining the night-mode tradeoff. Or carve a separate "prompter pairing" assertion.
- Run `swift test` (must stay 92+/0). Re-build and verify visually before declaring done.

## Done when
- Picker grid shows 6 presets where the four non-Toxic presets read as legitimate brand variations (no hues outside the canonical 6-color reference).
- Toxic Dark prompter renders text in Toxic Orange on Black Kite; Toxic Light still renders paper-on-ink. Both visibly differ in the picker swatches if their displayed swatches include prompt-text.
- Contrast tests pass for every preset against the relaxed prompter-text rule (≥4.5) and the existing pairings table.
- `swift test` green; YAML round-trip + derived-token tests still hold.
- `./scripts/build-app.sh` produces a clean signed + notarized + stapled build.

## Cold-start brief (paste verbatim to begin)

```
Redesign the four non-Toxic preset palettes (forest_dark, cobalt_dark, vapor_light, mono_light) to stay inside the canonical 6-color brand reference, and give toxic_dark a primary-colored prompter text (Toxic Orange on Black Kite — night-mode friendly) so it visibly differs from toxic_light.

Context:
- Repo: /Users/gaston/Projects/unshifty-app
- Worktree: check `git status --short`. The 6-theme preset system shipped in the prior session may still be uncommitted on `claude/focused-northcutt-63459d` (a worktree under `.claude/worktrees/`). If main has not yet absorbed it, either work on that branch or have the user merge first. If the worktree is dirty in any other way, invoke `repo-clean-workflow` before editing.
- Source of truth: `DESIGN.md` at the repo root — sections `## Colors` (canonical 6-color brand reference: Black Kite #351E1C, Morning Snow #F5F4ED, Amazon Mist #ECECDC, Aqua Mist #A0C9CB, Toxic Orange #FF6037, Garnet #733635) and `## Theme presets` (locked palette table). Stay inside this 6-color set for all palettes — DO NOT introduce new hues.
- Prior state: 6-theme preset system live, picker in Preferences → Theme, persistence via `appearance.themePreset`, signed build at ~/Applications/Unshifty.app stamped 9dd5b56-dirty. swift test green at 92/0.
- User feedback that motivated this session: "Cobalt Dark and Vapor Light seem off — there's no purple in our ref image, also the Cobalt Blue is not part of the ref image" + "Toxic Light and Toxic dark are identical. If to make a change, Toxic Dark should use Orange fonts to make it friendly for nigh time reading."

Task:
1. Open Preferences (Cmd+,) in ~/Applications/Unshifty.app to see the current four presets in the grid.
2. Read DESIGN.md's `## Colors` and `## Theme presets` sections.
3. Read `Sources/Unshifty/ThemePresets.swift` and `brand/themes/*.yaml` for current locked palettes.
4. Propose to the user — before editing — replacement palettes for forest_dark, cobalt_dark, vapor_light, mono_light that are rearrangements of the 6 canonical brand colors. Include the proposed primary, secondary, ink, paper, prompter surface for each, with measured WCAG ratios. Use the existing /tmp/contrast.py helper or rewrite it inline.
5. After user approval of palettes:
   - Update the six `Sources/Unshifty/ThemePresets.swift` literals.
   - Update the six `brand/themes/<id>.yaml` files to match.
   - For toxic_dark: change `promptText` from `paper` to `primary` (Toxic Orange #FF6037 on Black Kite #351E1C). Add a new prompter.text YAML token if needed (e.g., allow `primary` as a valid prompter.text value in addition to `text-on-ink` / `text-on-paper`); update the YAML round-trip test parser to accept it.
6. Update `Tests/UnshiftyTests/ThemeTests.swift`:
   - Round-trip tests still pass for all six.
   - Contrast tests still pass for the existing pairings.
   - Add (or relax) a prompter-text-vs-prompter-background assertion that allows ≥4.5 for toxic_dark (Toxic Orange on Black Kite is 5.16:1) while keeping ≥7 for the other five.
7. Update `DESIGN.md` `## Theme presets` palette table with the revised hex values and call out the Toxic Dark prompter-text-on-primary choice.
8. Run `swift test` — must stay 92+/0.
9. Run `./scripts/build-app.sh` (env: DEVELOPER_ID_APPLICATION + NOTARYTOOL_PROFILE from `~/.zshrc`) — must produce a signed + notarized + stapled build.
10. User does the visual verification themselves.

Acceptance criteria:
- The four non-Toxic preset palettes contain only colors that are derivations of the canonical 6 brand colors (Black Kite, Morning Snow, Amazon Mist, Aqua Mist, Toxic Orange, Garnet) — no introduced blue/purple/etc.
- Toxic Dark renders prompter text in Toxic Orange on Black Kite; Toxic Light renders paper-on-ink. Visibly different in the picker.
- All contrast pairings still hold per DESIGN.md (with the relaxed prompter-text-vs-prompter-bg rule for toxic_dark documented).
- swift test passes (92+/0); YAML round-trip and derived-token tests still hold.
- ./scripts/build-app.sh produces a clean signed build.

Constraints:
- Do not introduce new hues outside the canonical 6-color brand reference for the four non-Toxic presets. Variations come from rearrangement (which color is `primary`, which is `secondary`, ink/paper choices, prompter surface), not from new colors.
- Do not touch typography, spacing, rounded, motion, or elevation.
- Do not change ThemeManager, EnvironmentKey, or PreferencesSheet structure — those are stable.
- Do not change AnchorContextMenu's per-anchor color picker — out of scope (separate revamp queued).
- Do not commit or push without user direction. After the implementation, surface the diff and let the user commit.

Out of scope (deferred to follow-up sessions):
- Orbital button icon colors following theme text color — separate small task.
- AnchorContextMenu / right-click revamp in light of themes — separate design pass.
- A theme-toggle button on the orbit chrome (more accessible than Cmd+,) — separate UX task.
```
