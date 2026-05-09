# Anchor Chrome Buttons — UX/UI Design Handoff

**Scope:** The orbital buttons surrounding the red anchor circle (the `EdgeChromeOverlay`).
**Out of scope:** The anchor circle itself, the script content, the empty-state card, the inline editor, the Scripts window. Do not touch any of those.

**Source files**

- [EdgeChromeOverlay.swift](Sources/Unshifty/EdgeChromeOverlay.swift) — layout and button definitions
- [KeycapButton.swift](Sources/Unshifty/KeycapButton.swift) — visual system for the keycap style

**Design system currently in use:** "Night · On-air" — every control is a tactile round keycap that lifts 3 pt when idle, sinks to its socket on press. Two tones are in active use:

- `.matte` — black bezel, near-black cap, red (`#e63b2e`) icon. Used for almost every button.
- `.ember` — deep red cap, cream icon. Used only for the play/pause hero.

Three additional tones exist but are unused on this surface (`.terracotta`, `.cream`, `.graphite`).

---

## 1. Inventory

Nine buttons orbit the anchor. Positions are stated as the angle passed to `orbitalPosition(_:)` (0° = right, -90° = top, +90° = bottom, +180°/-180° = left).

| # | Button | File:Line | Angle | Size | Tone | Active state | Frequency of use |
|---|--------|-----------|-------|------|------|--------------|------------------|
| 1 | Mirror H | [EdgeChromeOverlay.swift:112](Sources/Unshifty/EdgeChromeOverlay.swift:112) | -150° (top-left arc) | 48 | matte | `anchor.mirrorHorizontal` | Set once |
| 2 | Mirror V | [EdgeChromeOverlay.swift:125](Sources/Unshifty/EdgeChromeOverlay.swift:125) | -120° | 48 | matte | `anchor.mirrorVertical` | Set once |
| 3 | Lock | [EdgeChromeOverlay.swift:138](Sources/Unshifty/EdgeChromeOverlay.swift:138) | -90° (top center) | 48 | matte | `anchor.anchorLocked` | Occasional |
| 4 | Float (overlay) | [EdgeChromeOverlay.swift:151](Sources/Unshifty/EdgeChromeOverlay.swift:151) | -60° | 48 | matte | `anchor.overlayMode` | Occasional |
| 5 | Hints (?) | [EdgeChromeOverlay.swift:164](Sources/Unshifty/EdgeChromeOverlay.swift:164) | -30° (top-right arc) | 48 | matte | `coachmarks.visible` | Rare (help) |
| 6 | Speed | [EdgeChromeOverlay.swift:179](Sources/Unshifty/EdgeChromeOverlay.swift:179) | +150° (bottom-left) | 54 | matte | `showSpeedSlider` | Frequent |
| 7 | Font − | [EdgeChromeOverlay.swift:210](Sources/Unshifty/EdgeChromeOverlay.swift:210) | +32° (right) | 48 | matte | none | Frequent |
| 8 | Font + | [EdgeChromeOverlay.swift:221](Sources/Unshifty/EdgeChromeOverlay.swift:221) | +52° (right, lower) | 33.6 (48 × 0.7) | matte | none | Frequent |
| 9 | Reset | [EdgeChromeOverlay.swift:236](Sources/Unshifty/EdgeChromeOverlay.swift:236) | bottom cluster | 57 | matte | none | Frequent |
| 10 | Play / Pause | [EdgeChromeOverlay.swift:242](Sources/Unshifty/EdgeChromeOverlay.swift:242) | bottom cluster (centered) | 84 | **ember** | `playback.isPlaying` | Constant |

Reset and Play/Pause sit together as the `transportCluster` at `bottomControlStackPosition`.

---

## 2. Cross-Cutting UX Issues

Before per-button decisions, four problems apply across the surface:

### 2.1 Visual hierarchy is flat

Nine of the ten buttons share the same matte tone, the same red icon, and a near-identical size (48–57 pt). Only the ember play hero (84 pt) reads as primary. Everything else competes equally for attention. The viewer has no way to distinguish *"frequently used playback control"* from *"set-once camera setup"* without reading every icon.

The project's own design rule (LEARNINGS, "Tribesman test") states: *tertiary set-once settings belong in the right-click menu or Settings, not in the chrome.* Five of the nine non-hero buttons are tertiary by that rule.

### 2.2 Inconsistent sizing without a system

| Size | Buttons |
|------|---------|
| 33.6 | Font + |
| 48 | Mirror H, Mirror V, Lock, Float, Hints, Font − |
| 54 | Speed |
| 57 | Reset |
| 84 | Play |

Five sizes for ten buttons. The 48 → 54 → 57 progression is too subtle to read as intentional hierarchy and too large to read as the same size. Font + at 33.6 is jarring next to Font − at 48 — the comment in the code (*"sized so plus reads as a fine adjustment"*) is a clever idea but inverts the convention that **larger = more frequently used / more emphasis**. New users will read it as broken or disabled.

### 2.3 Two patterns for "live adjust" controls

- **Speed** uses one button with tap-to-flash-readout + long-press-to-open-slider (a hidden gesture).
- **Font** uses two buttons that each step ±2 pt.

Both are continuous values. Adjacent on the orbit. Different interaction models. The user has to learn two paradigms for the same kind of task.

### 2.4 Top-arc clutter

Five buttons are crammed across the upper half of the orbit (-150° to -30°). On a 220 × 220 pt anchor — the default — they collide with the circle's edge and with each other (`orbitRadius` adds `+ sideWeight * 16` to push them outward, which is a smell that the natural radius is too tight).

---

## 3. Per-Button Decisions

Decisions use the **Tribesman test** as primary criterion: *would a user touch this control in a typical session?* If no → move it off the orbit.

### 3.1 Mirror H · **Modify (move off orbit)**

- **Why:** Set once when the camera is positioned. Never adjusted mid-take. The orbit is reserved for active use; this is configuration.
- **Move to:** Right-click context menu under a "Camera" submenu (alongside Mirror V), and Settings → Anchor.
- **Keep keyboard shortcut** if one exists; if not, expose `⇧⌘H` and `⇧⌘V`.

### 3.2 Mirror V · **Modify (move off orbit)**

- Same rationale as Mirror H. Pair them in the same context-menu group.

### 3.3 Lock · **Keep, demote**

- **Why keep:** Sometimes engaged mid-session to prevent accidental resize during a take.
- **Modify:** Demote visually — smaller (40 pt), lower contrast icon (use `.tertiary` foreground when inactive). Active state remains the red glow.
- **Position:** Stays on the orbit but moves to a less prominent angle (e.g. -110°, paired with the Float button as "stage controls").

### 3.4 Float (overlay mode) · **Keep, demote**

- **Why keep:** Overlay mode is a real workflow toggle when reading over a Zoom call.
- **Modify:** Same demotion as Lock. Group together with Lock as "stage controls."

### 3.5 Hints (?) · **Modify (move off orbit)**

- **Why:** Help is a learn-once affordance. The trimmed first-run coachmarks now ship with the empty-state hero (just landed in `3acb9ec`), so most users never need this button after their first session.
- **Move to:** The macOS **Help** menu — add an item *"Show Gesture Hints"* that calls `coachmarks.show()`. Cost: ~6 lines in [TeleprompterCommands.swift](Sources/Unshifty/TeleprompterCommands.swift). This also makes hints discoverable for keyboard-driven users who don't see the chrome.
- **Result:** One fewer orbital button; help lives where users expect it on macOS.

### 3.6 Speed · **Keep, modify interaction**

- **Why keep:** Frequent live adjust during practice. Belongs on the orbit.
- **Modify:**
  - Replace tap-to-flash + long-press-to-slider with a single interaction model. **Recommend:** click opens the popover slider directly (drop the readout flash). Power users already have Cmd-scroll.
  - Show the current speed % as a small numeric superscript on the keycap when value ≠ 100% — same affordance as a thermostat dial. This eliminates the need for the readout flash entirely.
  - Drop the +6 pt size bump. Use the standard 48 pt orbital size.

### 3.7 / 3.8 Font − / Font + · **Modify both (resize, re-pair)**

- **Why keep:** Frequent live adjust during read-throughs.
- **Modify:**
  - Make both buttons the **same size** (48 pt). The "+ smaller as fine adjustment" idea inverts the universal convention; it's clever but illegible. Fine adjustment can be exposed via long-press → opens a slider, mirroring the Speed pattern after 3.6 lands.
  - Pair them visually in a single capsule (segmented-control style) rather than two free orbital buttons. Tighter, reads as one control with two halves. See **§4.1** for the proposed segmented capsule.
  - Long-press either half → opens a font-size slider popover. Now Speed and Font share the same interaction grammar.

### 3.9 Reset · **Keep, no change**

- Frequent. Clearly differentiated by position (left of play hero) and size (57 pt — currently reads as paired with the play hero). Glyph (`arrow.uturn.backward`) is unambiguous. Leave it alone.

### 3.10 Play / Pause · **Keep, no change**

- The hero. Ember tone, 84 pt, glow when active. This is the one place hierarchy is doing its job. Don't touch it.

---

## 4. Layout & Visual Recommendations

### 4.1 Proposed orbit (after the changes above)

| Position | Control | Size | Tone | Notes |
|----------|---------|------|------|-------|
| Top-left arc (~-130°) | Lock | 40 | matte (low-contrast inactive) | Demoted utility |
| Top-right arc (~-50°) | Float | 40 | matte (low-contrast inactive) | Demoted utility |
| Right (~+40°) | Font ± segmented capsule | 48 H × ~96 W | matte | One unit, two tap zones |
| Bottom-left (~+150°) | Speed | 48 | matte | Standard size, tap = open slider |
| Bottom center | Reset + Play | 57 + 84 | matte + ember | Unchanged |

Total: 5 controls visible on the orbit (down from 9), plus the transport cluster at the bottom. The result is calmer, gives the play hero more room to dominate, and reads as three groups: *stage controls (top), live-adjust (sides), transport (bottom)*.

Mirror H, Mirror V, and Hints leave the orbit entirely.

### 4.2 Tone usage going forward

Keep the tone palette small and meaningful:

| Tone | Used for |
|------|----------|
| `.ember` | Play/pause hero **only** |
| `.matte` (full contrast) | Frequently-used controls — Speed, Font ±, Reset |
| `.matte` (de-emphasized: icon at 60% opacity when inactive) | Stage controls — Lock, Float |

Active state remains the red `glowColor` shadow. This is good — leave it alone.

`.terracotta`, `.cream`, `.graphite` are unused on this surface and should remain unused; introducing them here would dilute the night/on-air theme. They're available for the day-mode variant when it ships.

### 4.3 Sizing system

Pick **three** sizes and stick to them:

- **40 pt** — demoted utility (Lock, Float)
- **48 pt** — standard orbital (Speed, Font ±, and any future controls)
- **57 / 84 pt** — transport cluster (paired heroes)

Drop 33.6 and 54.

### 4.4 Spacing

The current `orbitRadius` math has special cases for `sideWeight` (+16 pt) and `bottomWeight` (+20 pt). After the orbit is sparser (5 controls vs 9), these compensations can be reduced or removed. Aim for a single base radius with a small font-size-dependent padding only.

---

## 5. Accessibility Audit

| Area | Current | Recommendation |
|------|---------|----------------|
| **Tap targets** | 48 pt is above HIG's 44 pt minimum. ✅ | Keep ≥ 44 pt for any button on the orbit. The proposed 40-pt demoted utilities are *below* HIG; either keep them at 44+ or accept the risk and document it. **Recommend: 44 pt floor.** |
| **Color contrast** | Red icon `#e63b2e` on cap top `#181618` ≈ 4.3:1. Borderline for AA at body text but icons aren't text. ✅ for icons. | Keep. If body labels are added later (e.g. on hover tooltip), verify those separately. |
| **Active vs inactive** | Active state = red glow shadow (`p.glowColor.opacity(0.55)`, radius 14). Distinctive but only color/glow. | Add a subtle **inset ring** (1 pt, `iconColor` at 0.30) when active. Now active is communicated by both glow *and* shape — works for users with reduced transparency or low vision. |
| **Press state** | Cap sinks 3 pt + dark inset shadow. ✅ Tactile. | Keep. |
| **Disabled state** | `opacity(0.5)`. Crude — applied to the whole composite. | Render the cap in a desaturated palette (use `.graphite` tone for disabled) instead of a 50% alpha pass. Reads as a real material state, not a ghost. |
| **Keyboard focus** | None visible. SwiftUI's default focus ring is suppressed by `.contentShape(Rectangle())` and the custom gesture. | Add a focus ring: when the button is in `@FocusState`, overlay a 2 pt stroke in `.accentColor` at 80% opacity, offset 2 pt outside the bezel. Critical for keyboard-only and switch-control users. |
| **VoiceOver labels** | `.help()` text only — `.help` becomes the tooltip but VoiceOver reads the symbol name, which is gibberish (e.g. *"arrow.left.and.right.righttriangle..."*). | Add `.accessibilityLabel(_:)` to **every** orbital button. Use the same human-readable string the `.help` tooltip uses. Currently only `positionScrubBand` has one. |
| **Reduced motion** | The 0.06 s spring on press and 0.22 s opacity fade ignore `accessibilityReduceMotion`. | Wrap animations in `@Environment(\.accessibilityReduceMotion)` and switch to instant changes when true. |

---

## 6. Interaction States — full spec for the three retained tones

| State | Matte (full) | Matte (demoted) | Ember |
|-------|--------------|------------------|-------|
| Idle | Cap raised 3 pt, red icon at 100% | Cap raised 3 pt, red icon at 60% | Ember cap raised 3 pt |
| Hover (mouse) | Add 2 pt rim-light glow on the cap top edge (already implicit via the rim gradient; consider intensifying by 30% on hover) | Bump icon to 80% | Slight ember lighten (capTop +5% L) |
| Pressed | Cap flush + dark inset gradient (already implemented) | Same | Same |
| Active | Red glow shadow + new 1 pt inset ring | Same | Red glow shadow already strong; consider a subtle outward halo at radius 18 |
| Disabled | `.graphite` palette swap, no glow, no press travel | Same | n/a (hero is never disabled — playback always toggleable, even with empty script if we choose) |
| Focus | 2 pt accent ring outside bezel, 2 pt offset | Same | Same |

Hover doesn't currently exist as an explicit state in `KeycapButton`. Adding it is ~4 lines: an `@State var hovered` driven by `.onHover { hovered = $0 }`, gated through the rim gradient's intensity.

---

## 7. Implementation Punch List

In dependency order, smallest first. Each item is independently shippable.

1. **Add `.accessibilityLabel` to every orbital button.** ~20 min. No visual change, immediate VoiceOver win. ([EdgeChromeOverlay.swift](Sources/Unshifty/EdgeChromeOverlay.swift))
2. **Move Mirror H / Mirror V to the right-click context menu.** Add the same toggles to Settings → Anchor. Delete `mirrorHButton`, `mirrorVButton` and their orbit positions. ~45 min. ([AnchorContextMenu.swift](Sources/Unshifty/AnchorContextMenu.swift), [SettingsView.swift](Sources/Unshifty/SettingsView.swift) or wherever anchor settings live)
3. **Move Hints to the Help menu.** Add a `CommandGroup(replacing: .help)` item that calls `coachmarks.show()`. Delete `hintsButton` from the orbit. ~15 min. ([TeleprompterCommands.swift](Sources/Unshifty/TeleprompterCommands.swift))
4. **Resize Font + to 48 pt** to match Font −. One-line fix. Long-press → slider can come later as item 8.
5. **Demote Lock and Float** to 44 pt (not 40 — see §5) with `iconColor` at 60% opacity when inactive. Reposition both to a single "stage controls" pair (e.g. -110° and -70°). ~30 min.
6. **Drop the +6 size bump on Speed.** Speed becomes 48 pt. Replace tap-flash-readout with tap-opens-slider. ~20 min.
7. **Pair Font ± as a segmented capsule.** Most invasive layout change. Build a new `KeycapSegmentedPair` view in [KeycapButton.swift](Sources/Unshifty/KeycapButton.swift) that shares a bezel and splits the cap into two tap zones. ~2 h.
8. **Long-press on Font and Speed → unified slider popover.** Refactor the existing `SpeedSliderPopover` into a generic `KeycapSliderPopover<Value>` that the font long-press also uses. ~1 h.
9. **Hover state in `KeycapButton`.** ~30 min.
10. **Focus ring for keyboard / switch-control.** Wire `@FocusState`. Test with VoiceOver and Full Keyboard Access. ~1 h.
11. **Disabled state via `.graphite` palette swap.** ~30 min.
12. **Respect `accessibilityReduceMotion`.** ~15 min.

**Total estimate:** ~7 hours of focused work, mergeable as 5–8 small PRs.

---

## 8. What we explicitly chose not to do

These came up in evaluation but are deliberately out of scope:

- **Don't redesign the keycap visual itself.** The "Night · On-air" tactile aesthetic is a defining trait of Unshifty. Recommendations operate within that style.
- **Don't change the play hero.** It's the one element of the chrome where hierarchy works.
- **Don't add new controls.** Several came to mind (theme toggle, mirror display, presenter notes) — none belong on this surface; they belong in Settings or a new toolbar.
- **Don't move the transport cluster.** Bottom-center is correct; muscle memory matters.
- **Don't introduce new tones from the palette.** `.terracotta` / `.cream` / `.graphite` stay reserved for the day-mode theme.

---

## Acceptance criteria (when this work is "done")

- The orbit shows **at most 6 controls** (5 plus the transport cluster of 2 = 7 total).
- Every visible button has a VoiceOver-readable label that matches its tooltip.
- Sizing uses three values only: 44, 48, and the transport pair (57/84).
- Active / hover / pressed / disabled / focus are all visually distinct.
- No regression in scroll, fade, optic, or anchor geometry — those are locked.
- The "Tribesman test" can be applied to every remaining button without a "this is set once" answer.
