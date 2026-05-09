# Next — Unshifty

**Wire up Hardened Runtime signing and notarization so `./scripts/build-app.sh` produces a Gatekeeper-clean `~/Applications/Unshifty.app` users can launch without right-click → Open.**

**Intelligence:** Medium
**Effort:** Medium
**Best-fit agent:** Claude Code — the certificate acquisition and `notarytool store-credentials` step is human-only (Apple Developer portal + keychain prompt), but every script wiring, `entitlements` audit, dry-run signature verification, and end-to-end "fresh-Mac" launch test is Claude Code work.

## Why
The two biggest pre-launch UX gaps (empty-state hero, anchor chrome) have shipped. The remaining standing blocker on every prior STATUS is signing: `scripts/build-app.sh:111-149` is already structured to sign and notarize when `DEVELOPER_ID_APPLICATION` and `NOTARYTOOL_PROFILE` env vars are set, but it's a no-op today because they aren't. Until a release build is signed + notarized + stapled, anyone who downloads Unshifty hits "Apple cannot verify…" and most quit there. This is the last gate between the current internal build and a shareable v0.

## How to start
- Work from `/Users/gaston/Projects/unshifty-app`. Working tree is clean on `main` at `830be50`. Run `git status --short` and `./scripts/prune-worktrees.sh` first; if either flags anything, resolve first.
- **User prerequisite (one-time):** the user needs an Apple Developer Program account, a *Developer ID Application* certificate installed in the login keychain (Xcode → Settings → Accounts → Manage Certificates → +), and a notarytool keychain profile (`xcrun notarytool store-credentials "AC_NOTARY" --apple-id <id> --team-id <team> --password <app-specific-pwd>`). If none of these are in place, surface that as the first blocker and stop.
- Once prerequisites exist, audit `Resources/Unshifty.entitlements` against what the app actually needs at runtime (Hardened Runtime allows almost nothing by default — likely needed: `com.apple.security.cs.disable-library-validation` only if dynamically loading; `com.apple.security.automation.apple-events` for the existing `osascript` quit; nothing else unless the build surfaces a runtime denial).
- Export the two env vars in the user's shell profile (or have them paste once into the session): `DEVELOPER_ID_APPLICATION='Developer ID Application: <Name> (<TEAMID>)'` and `NOTARYTOOL_PROFILE='AC_NOTARY'`. Then run `./scripts/build-app.sh` end-to-end and verify the output includes `signing`, `verifying signature`, `notarizing`, and `stapling` lines. The script already submits a zip to `xcrun notarytool submit … --wait` and staples on success.
- Verify on a clean target: `xcrun stapler validate ~/Applications/Unshifty.app` should return `accepted`. Then `spctl -a -vvv -t install ~/Applications/Unshifty.app` should return `accepted` with `source=Notarized Developer ID`. If you have access to a second Mac (or a fresh user account on this one), copy the bundle over and double-click — it should launch with no prompt.

## Done when
- `./scripts/build-app.sh` runs to completion with both env vars set, producing a signed + notarized + stapled `~/Applications/Unshifty.app`.
- `xcrun stapler validate ~/Applications/Unshifty.app` returns `accepted`.
- `spctl -a -vvv -t install ~/Applications/Unshifty.app` reports `Notarized Developer ID`.
- A fresh-context launch (second Mac, fresh user account, or fresh Gatekeeper quarantine bit via `xattr -w com.apple.quarantine '0083;…' …` then double-click) opens the app without any "Apple cannot verify" dialog.
- `swift test` still passes (65 tests, 0 failures).

## Cold-start brief (paste verbatim to begin)

```
Wire up Hardened Runtime signing + notarization for Unshifty so ./scripts/build-app.sh produces a Gatekeeper-clean ~/Applications/Unshifty.app.

Intelligence: Medium
Effort: Medium
Best-fit agent: Claude Code — certificate + notarytool store-credentials are human-only, but the entitlements audit, env wiring, dry-run signing, and Gatekeeper verification are Claude Code work.

Context:
- Repo: /Users/gaston/Projects/unshifty-app
- Worktree: clean on main at 830be50; single worktree (no .claude/worktrees/ or .codex/worktrees/ entries). Run `git status --short` and `./scripts/prune-worktrees.sh` first; resolve anything flagged.
- Relevant prior state: scripts/build-app.sh already has a sign_and_notarize() block (lines ~111–149) that no-ops when DEVELOPER_ID_APPLICATION is unset. Resources/Unshifty.entitlements exists. Anchor chrome handoff and empty-state hero are both shipped on main.
- Current blocker: Both env vars are unset, so every release build is unsigned. End users hit "Apple cannot verify the developer of Unshifty" and most won't proceed.
- References: STATUS.md, NEXT.md, scripts/build-app.sh (sign_and_notarize block), Resources/Unshifty.entitlements, LEARNINGS.md (2026-05-08 entry on stamped builds + canonical install).

Task:
1. Run `git status --short` and `./scripts/prune-worktrees.sh`. Resolve anything flagged.
2. Confirm with the user that they have: (a) an Apple Developer Program seat, (b) a Developer ID Application certificate in their login keychain, and (c) a notarytool keychain profile. If any are missing, surface what's missing and stop — these are user-only steps.
3. Audit Resources/Unshifty.entitlements vs. the app's actual runtime needs under Hardened Runtime. Document the rationale for any entitlement kept; remove anything not justified by a runtime denial.
4. Have the user export DEVELOPER_ID_APPLICATION and NOTARYTOOL_PROFILE in the current shell (or persist in ~/.zshrc with their consent). Then run ./scripts/build-app.sh end-to-end. Capture and surface any signing or notarization errors.
5. Verify the signed bundle: `xcrun stapler validate ~/Applications/Unshifty.app` (expect `accepted`); `spctl -a -vvv -t install ~/Applications/Unshifty.app` (expect `Notarized Developer ID`).
6. Test on a fresh Gatekeeper context (second Mac, fresh user account, or set the quarantine xattr and double-click). Confirm no "Apple cannot verify" dialog.
7. Re-run `swift test` (expect 65 passing).

Acceptance criteria:
- ./scripts/build-app.sh produces a signed + notarized + stapled ~/Applications/Unshifty.app.
- stapler validate returns `accepted`; spctl reports Notarized Developer ID.
- Fresh-Gatekeeper launch shows no developer-verification dialog.
- swift test green (65 tests, 0 failures).

Constraints:
- Do not modify Anchor scroll/rewind math, fade/optic layers, or persistence.
- Keep entitlements minimal — every entitlement added expands the trust surface and complicates future App Store moves.
- Do not commit secrets (any leaked Apple ID, app-specific password, or team ID is a vault item, not a repo file).
- If a notarization run fails, capture the `xcrun notarytool log <submission-id>` output before retrying — Apple's rejections are detailed and silently retrying wastes minutes per attempt.
```
