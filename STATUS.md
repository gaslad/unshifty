# Status — Unshifty

**Last updated:** 2026-05-10 18:29 AEST
**Last session:** Published `v0.1`, settled the GitHub visibility cleanup, and returned the handoff to real Unshifty product work.

## Current state
- `main` is current and clean; `origin/main` includes the visibility-policy docs merge (`3d26a50`).
- `gaslad/unshifty` remains intentionally public with `main` as default and release `v0.1` live with `Unshifty-v0.1.zip` attached.
- The app’s recent product work is landed on `main`: 6-theme preset system, brand-palette redesign, theme-aware orbital chrome icons, and the v0.1 packaging/release flow.
- Theme switching resets prompt background/text to the active preset, while per-anchor color overrides in `AnchorContextMenu` remain local overrides by design.

## Recently changed
- Published the `v0.1` GitHub release and verified the zip asset download path.
- Settled account-level repo visibility: `unshifty` and `ground-os` stay public; `hyperbot` and `markdownToGoogleDocs` were flipped private.
- Recorded the visibility decision in repo docs, then cleared `NEXT.md` back to product work.

## Known issues / blockers
- Anchor chrome still carries tertiary controls that the existing design handoff says should move off the orbital surface.
- The strongest next cleanup is `docs/ANCHOR_BUTTONS_HANDOFF.md` item 2: move Mirror H / Mirror V into `AnchorContextMenu` and Settings, then remove those orbit buttons.
