# Next — Unshifty

**Reshape the anchor chrome to a ⌒-shape (bottom-half-only) orbit, fix the broken Lock button, convert Speed to a tortoise/rabbit segmented pair, and add a double-click-outside-ring gesture for Float.**

**Intelligence:** Medium
**Effort:** Medium
**Best-fit agent:** Claude Code — multi-file refactor across `EdgeChromeOverlay.swift`, `ScrollWheelMonitor.swift`, `TeleprompterViewport.swift`, plus a new background-settings popover and a window-only gesture surface. Needs judgment on geometry and consistency, not mechanical edits.

## Why
Anchor chrome shipped 2026-05-09 (`86e7f8b`) introduced a 5-button orbit + transport. After 24h of real use, the user found:
1. **Top arc is half-empty** after Lock/Float demotion — the orbit metaphor weakens. Better to drop the top arc entirely (⌒-shape) than fill it with low-value buttons.
2. **Lock is broken** — only blocks edge-drag; scroll-wheel and viewport-drag still scrub.
3. **Speed slider feels clumsy** — tortoise/rabbit pair (mirroring Font ±) is more discoverable and precise. Long-press still opens the slider for fine control.
4. **Float as a discoverable icon is forgettable** — pair the icon with a "double-click outside the red ring within the window" gesture that toggles a 75%-size, 75%-opacity floating mode. Right-click in the same area opens a page-background settings popover (additive — does not replace the anchor right-click menu).

## How to start
- Work from `/Users/gaston/Projects/unshifty-app`. Working tree clean on `main` at `8d3d4c2`. Run `git status --short` and `./scripts/prune-worktrees.sh` first; if either flags anything, resolve before editing.
- Read `Sources/Unshifty/EdgeChromeOverlay.swift` end-to-end. The orbit positions (`-110`, `-70`, `150`, `42`, `bottomControlStackPosition`) and demotedDiameter logic are at lines 87–135. The broken lock guard is at line 68.
- Read `Sources/Unshifty/ScrollWheelMonitor.swift` and `Sources/Unshifty/TeleprompterViewport.swift:343` (viewport drag-scrub) — both need the `anchorLocked` guard added.
- Read `Sources/Unshifty/AnchorContextMenu.swift` to understand the existing anchor right-click; the new "page background" right-click is a separate surface, not a modification of this menu.
- Match the Font segmented pair pattern at `EdgeChromeOverlay.swift:168-194` when building the new Speed pair.

## Done when
- Lock button actually prevents *all* scrubbing paths (edge-drag, scroll-wheel, viewport-drag); locked state is visually obvious (graphite ring or icon-only feedback acceptable).
- Anchor chrome is ⌒-shape: no buttons in the top hemisphere; Lock + Float relocated to inline positions in the bottom orbit (demoted size).
- Speed is a `KeycapSegmentedPair` (tortoise / rabbit) at the lower-left position; tap = ±5 WPM (or ±5%, pick whichever maps cleanly to the existing 0–220 range), long-press = slider popover (reuses `KeycapSliderPopover`).
- Double-click in the window's non-ring area toggles float mode; floated state is visibly 75%-size + 75%-opacity; double-click again restores. Float icon button still works as the keyboard/discoverable equivalent.
- Right-click in the window's non-ring area opens a page-background popover (color + opacity controls, distinct from the anchor right-click). Anchor right-click (Camera/Mirror) is unchanged.
- Text remains non-selectable in playback (verify the new double-click gesture doesn't conflict with text selection).
- `swift test` green (65 tests, 0 failures).
- `~/Applications/Unshifty.app` rebuilt via `./scripts/build-app.sh` and the About panel reflects the new commit.

## Cold-start brief (paste verbatim to begin)

```
Reshape the anchor chrome to a ⌒-shape (bottom-half-only) orbit, fix the broken Lock button, convert Speed to a tortoise/rabbit segmented pair, and add a double-click-outside-ring gesture for Float.

Context:
- Repo: /Users/gaston/Projects/unshifty-app
- Worktree: clean on main at 8d3d4c2; only `?? .claude/worktrees/` untracked. Run `git status --short` and `./scripts/prune-worktrees.sh` first; resolve anything flagged before editing.
- Relevant prior state: anchor chrome 2026-05-09 (commit 86e7f8b) shipped a 5-button orbit + transport. App is signed/notarized/launch-verified on a fresh user account (signing is unblocked).
- Current blockers being addressed:
  (a) Lock button broken — only the edge-drag path honours `anchor.anchorLocked` (`EdgeChromeOverlay.swift:68`). Scroll-wheel scrub (`ScrollWheelMonitor.swift:30`) and viewport drag-scrub (`TeleprompterViewport.swift:343`) bypass it.
  (b) Top arc is half-empty after Lock/Float demotion; user wants the top hemisphere removed entirely.
  (c) Speed slider is clumsy; user wants tortoise/rabbit pair mirroring Font ± behaviour (tap = step, long-press = slider).
  (d) Float icon is forgettable; user wants a window-only double-click-outside-ring gesture that toggles a visible 75%/75% floating mode, plus right-click-outside-ring → page-background settings popover (additive, not replacing the anchor right-click).
- References: STATUS.md, NEXT.md, Sources/Unshifty/EdgeChromeOverlay.swift (lines 87–194), Sources/Unshifty/ScrollWheelMonitor.swift, Sources/Unshifty/TeleprompterViewport.swift (line 343), Sources/Unshifty/AnchorContextMenu.swift, LEARNINGS.md (anchor-owns-controls rule).

Task:
1. Run `git status --short` and `./scripts/prune-worktrees.sh`. Resolve anything flagged before editing.
2. Fix the Lock bug first — extend the `anchor.anchorLocked` guard to scroll-wheel and viewport drag-scrub paths. Verify by locking, then attempting to scrub via every input method (edge drag, scroll wheel, viewport drag). All three must be blocked when locked.
3. Refactor `EdgeChromeOverlay.swift` corners() to a ⌒-shape: remove `lockButton.position(orbitalPosition(for: -110))` and `floatButton.position(orbitalPosition(for: -70))` from the top arc. Relocate Lock and Float to inline positions in the bottom hemisphere (demoted size). Pick angles that don't collide with Speed (150°), Font pair (42°), or the bottom transport cluster.
4. Convert Speed to a `KeycapSegmentedPair` modelled on the existing Font pair (`EdgeChromeOverlay.swift:168-194`): tortoise (left, decrease) / rabbit (right, increase). Tap = ±5 WPM step (or whatever maps cleanly to the 0–220 internal range — pick once and document). Long-press = open `KeycapSliderPopover` (reuse the existing component).
5. Add a window-only gesture surface that catches double-click + right-click in the non-ring area of the anchor's host window:
   - Double-click → toggle anchor.overlayMode AND apply 75%-scale + 75%-opacity to the window. Double-click again restores 100%/100%. Float icon button continues to mirror this state.
   - Right-click → present a page-background popover (color + opacity). This is a NEW surface; it does NOT modify or replace the existing `AnchorContextMenu.swift` (Camera, Mirror) which fires from right-click on the anchor itself.
   - Verify text is non-selectable in playback so double-click does not collide with word selection.
6. Run `swift test`. All 65 must still pass; add new tests if you add new pure-logic helpers (e.g., the WPM step math).
7. Rebuild: `./scripts/build-app.sh`. About panel should reflect the new commit. No need to re-notarize manually — the script handles it via the persisted env vars.

Acceptance criteria:
- All three scrub paths (edge, scroll-wheel, viewport-drag) are blocked when `anchorLocked == true`.
- Anchor chrome has zero buttons in the top hemisphere; Lock and Float live inline in the bottom orbit at demoted size.
- Speed is a tortoise/rabbit segmented pair with tap = ±step and long-press = slider, visually consistent with the Font pair.
- Double-click in the window's non-ring area toggles a visible 75%-size + 75%-opacity floating mode; double-click again restores.
- Right-click in the window's non-ring area opens a page-background popover; the anchor right-click menu is unchanged.
- swift test green (65 tests, 0 failures); ~/Applications/Unshifty.app rebuilt and runs.

Constraints:
- Do not modify Anchor scroll/rewind math in `PlaybackEngine.swift`, fade/optic layers, or `Persistence.swift`.
- Do not propose Settings as the home for any anchor control — anchor owns its own controls (LEARNINGS 2026-05-09).
- Keep the orbit metaphor coherent: ⌒-shape means bottom half only, no asymmetric stragglers.
- Keep the Float icon. The new gesture is additive, not a replacement.
- Do not reintroduce a "Lock" affordance unless the guard fix is verified across all three scrub paths.
```
