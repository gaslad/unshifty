# Status — Unshifty

**Last updated:** 2026-05-10 14:00 AEST
**Last session:** Shipped ⌒-shape orbit + Lock fix + tortoise/rabbit Speed pair + double-click-outside-ring float gesture; rebalanced orbit angles for symmetric layout; landed `DESIGN.md` as the source-of-truth design-token spec.

## Current state
- Active branch: `main` at `49231a9`. Single worktree at `/Users/gaston/Projects/unshifty-app`. Working tree clean (only `?? .claude/worktrees/`).
- `swift test` green: 65 tests, 0 failures.
- `~/Applications/Unshifty.app` is signed, notarized, stapled, and launch-verified on a fresh macOS user account. Signing/notary infra persistent (`AC_NOTARY` keychain profile, `DEVELOPER_ID_APPLICATION` + `NOTARYTOOL_PROFILE` exported in `~/.zshrc`).
- Anchor chrome is now ⌒-shape (bottom-half-only orbit). Lock honoured across all three scrub paths. Speed is a tortoise/rabbit `KeycapSegmentedPair` with long-press → slider. Double-click on the stage background toggles 75%-size + 75%-opacity float; right-click on the stage background opens a page-background context menu.
- `DESIGN.md` (696 lines) is committed at the repo root: YAML token surface, typography/spacing/rounded/motion/elevation tokens, future theme-presets contract, and migration map from hardcoded color call sites to `theme.<token>` indirection.

## Recently changed
- `Sources/Unshifty/EdgeChromeOverlay.swift` — ⌒-shape orbit with symmetric angles (Float 20°, Font pair 45°, Speed pair 135°, Lock 160°); tortoise/rabbit Speed pair (`309353b`, `7f763f6`).
- `Sources/Unshifty/ContentView.swift` — scroll-wheel Lock guard; double-click + right-click gestures on stage background (`309353b`).
- `Sources/Unshifty/TeleprompterViewport.swift` — viewport drag-scrub Lock guard (`309353b`).
- `Sources/Unshifty/WindowConfigurator.swift` — float mode reworked from full-screen fill to 75%-frame + `alphaValue=0.75`, with pre-float frame restore (`309353b`).
- `Sources/Unshifty/AnchorContextMenu.swift` — `AnchorColorPresets` made internal so `ContentView` can reuse it (`309353b`).
- `DESIGN.md` — new at repo root (`49231a9`).

## Known issues / blockers
- None functional. Older Dock launchers may still point at a per-checkout `dist/Unshifty.app`; drag `~/Applications/Unshifty.app` into the Dock to refresh. Mirror H/V deliberately not duplicated into `PreferencesSheet.swift` — anchor owns mirror (LEARNINGS 2026-05-09).
