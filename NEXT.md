# Next — Unshifty

**Live-check Anchor scroll and rewind geometry in the running renamed app.**

**Intelligence:** High
**Effort:** Medium

## Why
The rename and repo-folder move are complete, but the earlier scroll/rewind issue was not part of this refactor. A separate live pass should verify where the first rendered title line lands, where the script bottom lands, and whether drag, scroll, and playback signs all move content in the expected direction in the running Unshifty app.

## How to start
- Work from `/Users/gaston/Projects/unshifty-app`.
- Run `swift run` from the repo root.
- Use a short script with a title and a known final line.
- Inspect `Sources/Unshifty/TeleprompterViewport.swift`, `Sources/Unshifty/Appearance.swift`, `Sources/Unshifty/PlaybackEngine.swift`, and `Sources/Unshifty/EdgeChromeOverlay.swift`.
- Add temporary visual/log instrumentation only if the rendered geometry is still ambiguous.

## Done when
- Rewind visibly places the title at the intended Anchor start position.
- End-of-script shows the final line without unwanted blank overscroll.
- Direction semantics are documented in code/tests: increasing offset moves the script in the intended reading direction.
