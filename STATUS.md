# Status — Unshifty

**Last updated:** 2026-05-09 19:00 AEST
**Last session:** Verified Gatekeeper-clean signing on a fresh user account; aligned on the next anchor-chrome iteration (⌒-shape orbit + Lock fix + double-click float gesture).

## Current state
- Active branch: `main` at `8d3d4c2`. Single worktree at `/Users/gaston/Projects/unshifty-app`. Working tree clean (only `?? .claude/worktrees/`).
- `swift test` green: 65 tests, 0 failures (2026-05-09 18:17).
- `~/Applications/Unshifty.app` is signed, notarized, stapled, and **launch-verified on a fresh macOS user account** — no "Apple cannot verify" dialog. Distribution is unblocked.
- Signing infra persistent: `AC_NOTARY` keychain profile, `DEVELOPER_ID_APPLICATION` + `NOTARYTOOL_PROFILE=AC_NOTARY` exported in `~/.zshrc`.
- Anchor chrome from 2026-05-09 (commit `86e7f8b`) is shipped but the user is iterating on it — see `NEXT.md`.

## Recently changed
- `_ACTIVITY.log` — fresh-Gatekeeper launch confirmation (`8d3d4c2`).
- `scripts/build-app.sh` — auto-fetch `xcrun notarytool log` on rejection (`d00ff05`).

## Known issues / blockers
- **Lock button broken:** the `anchorLocked` guard at `EdgeChromeOverlay.swift:68` only blocks edge-chrome drag. Scroll-wheel scrub (`ScrollWheelMonitor.swift:30`) and viewport drag-scrub (`TeleprompterViewport.swift:343`) bypass it. Anchor still scrubs when locked — to be fixed in next session.
- Older Dock launchers may still point at a per-checkout `dist/Unshifty.app`. Drag `~/Applications/Unshifty.app` into the Dock and remove stale entry.
- Mirror H/V deliberately not duplicated into `PreferencesSheet.swift`; anchor owns mirror (LEARNINGS 2026-05-09).
