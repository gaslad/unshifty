# Next — LookLens Teleprompter

**Open the rebuilt app and manually verify the circular lens/progress behavior.**

**Intelligence:** Low
**Effort:** Low

## Why

The latest app bundle has been rebuilt with a red circular lens/progress control. The key product behavior to verify is that the paused circle resizes the lens, and pressing Play hides the circle while a red dot leaves a circular trail until the script ending reaches the top of the lens.

## How to start

- Open `dist/LookLens Teleprompter.app`.
- Confirm the paused lens shows a red circle instead of frame corners or a horizontal progress bar.
- Drag the red circle outward/inward and confirm it resizes the lens.
- Pinch on the red circle with a trackpad and confirm it scales the lens.
- Press Play and confirm the red circle disappears.
- Confirm the red dot appears, moves around the circle, and leaves a red trail as the script advances.
- Change the background color/opacity controls and confirm the lens area and window background stay visually unified.
- Watch several lines pass through the lens and confirm the center band stays straight/readable while the top and bottom lines tilt/scale/fade.
- Toggle **Lock Lens Box** and confirm drag/pinch/handles stop resizing.

## Done when

- The red circle is the visible paused resize affordance.
- The playing state shows only the red dot/trail progress, not the full circle.
- The lens area and window background use the same global background color/opacity.
- Drag/pinch resizing affects only the circular lens control.
- The app window remains independently resizable via normal macOS window edges/corners.
- Any remaining confirmed lens interaction issue is reduced to one clear next task.
