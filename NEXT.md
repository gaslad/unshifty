# Next — Unshifty

**Run a final live smoke check from the committed `dist/Unshifty.app`.**

**Intelligence:** Low
**Effort:** Low

## Why
The repo is checkpointed and automated verification passes. The last useful pre-distribution check is a quick live run from the built app bundle to confirm the committed package opens cleanly, loads the bundled Metal effect, and preserves the verified Anchor geometry in the actual app surface.

## How to start
- Work from `/Users/gaston/Projects/unshifty-app`.
- Open `dist/Unshifty.app`.
- Use a short script with a title, wrapped body text, and a known final line.
- Check rewind/reset, playback to the end, Anchor ring reveal/fade, drag resize, and trackpad pinch resize.

## Done when
- The app opens without missing-resource errors.
- Rewind starts at the verified 90% Anchor position and end playback lands at the 30% tail target.
- Anchor ring, drag resize, and trackpad pinch resize still behave correctly in the built app.
