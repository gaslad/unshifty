# Status — Unshifty

**Last updated:** 2026-05-09 18:20 AEST
**Last session:** Wired Hardened Runtime signing + notarization end-to-end; `~/Applications/Unshifty.app` is now Gatekeeper-clean.

## Current state
- Active branch: `main` at `5a9b550`. Single worktree at `/Users/gaston/Projects/unshifty-app`. Working tree clean (only `?? .claude/worktrees/`).
- `swift test` green: 65 tests, 0 failures (2026-05-09 18:17).
- `~/Applications/Unshifty.app` is signed, notarized, and stapled. `xcrun stapler validate` → accepted; `spctl -a -vvv -t install` → `Notarized Developer ID` / `AWAKEN STUDIOS PTY LTD (NF83JA9W26)`.
- Signing infrastructure fully in place: `AC_NOTARY` keychain profile created; `DEVELOPER_ID_APPLICATION` + `NOTARYTOOL_PROFILE=AC_NOTARY` exported in `~/.zshrc`. Future `./scripts/build-app.sh` runs are sign-and-notarize by default.
- Entitlements audited: empty dict (`Resources/Unshifty.entitlements`) confirmed correct — Carbon hotkeys, local NSEvent monitors, and GameController all function without additional entitlements under Hardened Runtime.
- Anchor chrome design handoff fully shipped (`830be50`). Empty-state hero shipped 2026-05-08. Both pre-launch UX gaps closed.
- Anchor scroll/rewind geometry verified per `docs/VIEWPORT_GEOMETRY.md` — last touched 2026-05-06.

## Recently changed
- `scripts/build-app.sh` — notarization failure path: auto-fetches `xcrun notarytool log <submission-id>` on rejection; cleans up zip on failure (`d00ff05`).
- `~/.zshrc` — added `DEVELOPER_ID_APPLICATION` and `NOTARYTOOL_PROFILE` exports.
- `/Users/gaston/.config/unshifty/signing.env` — written by env-vault (contains app-specific password, 0600).
- env-vault schema added: `/Users/gaston/Projects/_tools/apps/env-vault/schemas/unshifty-signing.json`.

## Known issues / blockers
- **Fresh-Gatekeeper launch not yet tested** on a second Mac or fresh user account — `spctl` guarantees it passes but a live double-click test is still pending. Low risk; do before public release.
- Older Dock launchers may still point at a per-checkout `dist/Unshifty.app`. Drag `~/Applications/Unshifty.app` into the Dock and remove stale entry.
- Mirror H/V deliberately not duplicated into `PreferencesSheet.swift`; anchor owns mirror (see LEARNINGS 2026-05-09).
