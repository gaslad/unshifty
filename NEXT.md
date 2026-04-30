# Next — LookLens Teleprompter

**Live-check and tune the lens chrome and fade visuals in the running app.**

**Intelligence:** Medium
**Effort:** Low

## Why
The code compiles and tests pass, but the latest changes are visual and interaction-heavy: circular background-colored fade, orbiting controls, WPM/font steppers, and the inline transport row. A live pass is the fastest way to catch crowding, opacity, and hit-target issues before committing or merging `tribal-ux`.

## How to start
- Run `swift run` from `/Users/gaston/Projects/looklens-teleprompter-app`.
- Resize the lens small and large, then test WPM/font steppers, transport buttons, and orbiting icon buttons.
- Change the background color, drag top/bottom fade bands, and inspect whether the fade blends without a rectangular box.
- If needed, tune `fadeTintEdgeOpacity`, `fadeTintMidOpacity`, and `readoutBottomPadding`, then run `swift test`.

## Done when
- Fade shows no rectangular wash and blends with the selected background color.
- Small-lens controls are clickable without crowding.
- `swift test` passes after any tuning.
