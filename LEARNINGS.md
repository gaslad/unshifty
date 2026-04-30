# Learnings — LookLens Teleprompter

Durable findings worth remembering across sessions. New entries on top.

---

## 2026-04-30 — Fade affordances should belong to the lens, not the text box

The first colored fade implementation used a red rectangular overlay over the text viewport. In screenshots it read as a solid red block, fought the circular lens, and reduced script readability. Durable rule: keep the readability behavior as the existing alpha mask, but make any visible fade affordance lens-shaped and subtle. The current implementation draws the tint as a circle matching `circleHUDScale`, uses `appearance.backgroundColor` rather than red, keeps the center transparent, and temporarily raises opacity only while dragging fade bands via `Appearance.fadePreviewActive`.

## 2026-04-30 — Compact lens controls need stable hit targets, not hover sliders

Small lens sizes made corner clusters, hover-reveal sliders, and bottom transport controls collide. The more reliable pattern is: top-level toggles orbit the outer circle, WPM and font size use always-visible stepper icons, and playback controls sit in one centered row below those chips. Avoid hover sliders on the lens surface for frequently adjusted controls; they expand unpredictably and make nearby hit targets fiddly.

## 2026-04-30 — Direct manipulation must respect physical input constraints

A 1:1 drag-on-text scrub gesture (cursor pulls content) is the most "Steve Jobs" gesture in theory but **fails on long scripts** because the cursor can't move beyond the window. Lesson: every direct-manipulation gesture needs a paired alternative for content larger than the input surface. Specifically:

- Plain trackpad scroll → the natural Mac gesture for traversing long documents; pair this with any direct drag gesture
- Edge band as proportional scrub bar → maps band height to total content length
- Keep 1:1 drag for fine adjustments only

Bug surfaced after Phase 5 shipped; user reported "can't reach the top of long scripts." Fixed in `83819d4` by adding plain scroll → scrub and scaling the left edge band proportionally. The plan's earlier pushback ("don't steal trackpad scroll for speed") was vindicated — scroll belongs to position, Cmd+scroll to speed.

## 2026-04-30 — Reset/anchor math must subtract fade depth

The reset offset originally placed the first line flush with the bottom of the lens. With `bottomFadeDepth = 0.20`, that put the title's bottom half inside the bottom fade band — half-faded, with empty space above it. User read this as "the script starts mid-way." Lesson: any "anchor" position math (reset, end-of-script, jump-to-heading) must add `fadeEnabled ? bottomFadeDepth × lensHeight : 0` so content lands **above** the fade. Fixed in `7b9997f` ([Appearance.swift](Sources/LookLensTeleprompter/Appearance.swift) `resetAnchorOffset`), with `onChange(of: appearance.fadeEnabled)` and `onChange(of: appearance.bottomFadeDepth)` watchers in [TeleprompterViewport.swift](Sources/LookLensTeleprompter/TeleprompterViewport.swift) so the anchor recomputes when fade changes.

## 2026-04-30 — Phased irreversible changes ship last, never first

Five-phase rework (`tribal-ux` branch). Phase 4 deleted `ControlOverlay.swift` (~474 lines) — the irreversible step. Phases 1–3 were strictly additive: the new `EdgeChromeOverlay` and `LensContextMenu` lived alongside the old panel. Every phase ended with a working build, so a partial rollback at any point would still leave a usable app. Lesson: when reworking large surfaces, additive-then-destructive ordering preserves rollback options through most of the work. The same pattern applies to schema migrations, API rewrites, etc.

## 2026-04-30 — SwiftUI gesture priority rules for nested + sibling views

Resolving multiple gestures on the lens (double-click → edit, drag → scrub, pinch on text → font, pinch on ring → lens resize, edge band drags) without a SwiftUI gesture-arena fight:

- **Sibling views** in a `ZStack` compete by hit-testing — topmost view at the click point wins. Use `.contentShape(Circle())` or `.contentShape(Rectangle())` to gate hit-testing to specific zones
- **`.simultaneousGesture`** lets a child view's gesture coexist with parent's (parent's gestures still fire)
- **`DragGesture(minimumDistance: 10+)`** does not preempt `SpatialTapGesture(count: 2)` on the same view — the threshold leaves room for a tap to register
- **Different gesture types** (Magnify, Drag, Tap) on the same view via `.simultaneousGesture` chain coexist because they consume different inputs (multi-touch vs movement vs press)

The lens HUD ring's `Circle().contentShape(Circle())` was the keystone — it lets a pinch on the ring resize the lens and a pinch on the text rectangle outside the ring resize the font, with no explicit conditional logic.

## 2026-04-30 — `Settings` scene is the canonical macOS Cmd+, hookup

For preferences sheets on macOS 13+, declaring a `Settings { ... }` scene in the App body wires `Cmd+,` to it automatically and uses standard window chrome (close button, no Done button needed). Don't roll a custom `.sheet` binding for this — the system one composes with `.environmentObject` chains correctly and behaves like every other Mac app's preferences. Used in [LookLensTeleprompterApp.swift](Sources/LookLensTeleprompter/LookLensTeleprompterApp.swift) for the 3-toggle preferences.

## 2026-04-30 — Tribesman test does NOT apply to set-once tertiary settings

Steve-Jobs framing: "even a tribesman would get it." Forcing this bar onto **every** setting produces invisible panels — long-press background for color picker, double-tap-and-hold for font weight, swipe-up for alignment, etc. Each invented gesture needs to be discovered, then memorized. That's a hidden panel in disguise. Lesson: apply tribesman test to **primary (constant)** and **secondary (per-session)** controls only. **Tertiary (set-once)** controls belong in OS-standard surfaces (right-click contextual menu on macOS, Cmd+, preferences for system integrations). The right-click menu in [LensContextMenu.swift](Sources/LookLensTeleprompter/LensContextMenu.swift) covers ~12 settings cheaply with zero discovery problem.
