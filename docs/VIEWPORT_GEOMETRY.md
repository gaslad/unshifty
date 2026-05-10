# Viewport Geometry Standard

This document locks the Anchor scroll behavior that was verified visually on
2026-05-05. Treat these as product decisions, not incidental math. This is an
active engineering standard: Anchor geometry has regressed before when viewport
math, measurement, fade, and visual effects were mixed together.

## Coordinate Model

- `ScriptScroller` renders a full Anchor-height spacer before the script.
- The scroll offset is applied as `.offset(y: -offset)`.
- Increasing offset moves the script upward, which is the forward reading
  direction for playback, nudges, wheel/drag scrubbing, and progress.
- The first visible script line's top position is:

```text
anchorHeight + leadingVisiblePrefix - resetOffset
```

- The script bottom position at end-of-playback is:

```text
anchorHeight + scriptHeight - maximumOffset
```

`measuredTotalHeight` should be preferred over estimated script height whenever
available because wrapped paragraphs can render much taller than the estimates.
The app also computes a deterministic wrapped-height fallback using the current
Anchor content width, font, and rendered lines. Maximum scroll uses the largest
of the live SwiftUI measurement and this wrapped fallback so long scripts do not
clamp early when a fresh geometry preference is delayed.

## Locked Behavior

This is the default script-viewer setup. If the user asks to reset the script
viewer, Anchor viewport, or scroll geometry to default, restore these values.

1. Reset/rewind starts the first visible script line's top edge at 90% of the
   Anchor height from the top. In plain terms, the script starts with its "nose"
   10% inside the Anchor.
2. End-of-playback stops when the script bottom reaches 30% of the Anchor height
   from the top. In plain terms, the script ends with its tail above the Anchor
   center, still visible inside the Anchor.
3. No additional trailing line allowance is applied after the 30% tail target.

These default values are enforced in `Appearance.resetAnchorOffset`,
`Appearance.maximumReadableOffset`, and `AppearanceTests`.

## Separate Visual Layers

The Anchor fade is a visual layer, not part of the scroll geometry contract.
`LensTextFadeMask` applies the opacity gradient to the rendered Anchor container:
40%-60% of Anchor height is fully readable, then opacity ramps toward the
top/bottom edges. `LensFadeMaskTests` owns the readable-band and edge-opacity
assertions.
`LensTextWarp` applies a subtle cinematic line/block transform based on each
line's position inside the Anchor coordinate space. It is also visual-only and
must not feed back into `Appearance` offsets, script height measurement, or
playback range calculation.
`LensOpticEffect` applies a shader-based old-lens treatment to the rendered
script layer, including subtle radial distortion and chromatic aberration near
the Anchor edges. The shader is vertically gated so the 40%-60% readable band
stays clean across long line widths. It is visual-only and must stay outside
scroll geometry.

Do not move fade-mask math back into `Appearance`; that class already owns the
scroll offsets and keeping fade/warp/shader effects separate makes it harder to
accidentally change text advancement while tuning visual treatment.

## Change Rule

Do not change Anchor scroll geometry without updating the tests and doing a live
visual check in `dist/Unshifty.app` with:

- a title at the top,
- a short wrapped paragraph near the end,
- a known final line,
- rewind/reset,
- playback to the maximum/end position.

If the visual result conflicts with the percentage math, trust the rendered
viewport and adjust with an explicit named allowance rather than changing signs
or adding hidden measurement views.

When resetting to default, use:

- `resetScriptTopRatioFromTop = 0.90`
- `endScriptBottomRatioFromTop = 0.30`
- no trailing-line allowance
- maximum scroll height = max(live measured height, deterministic wrapped
  fallback height)
