# Next — Unshifty

**Do a fresh-Gatekeeper launch test on a second Mac or fresh user account, then cut v0.1 release notes and share the app.**

**Intelligence:** Low
**Effort:** Low
**Best-fit agent:** Human-only — requires physical access to a second Mac or a fresh macOS user account; no code changes expected.

## Why
Signing and notarization are verified locally (`spctl` → `Notarized Developer ID`). The one remaining pre-ship gate is a live double-click in a fresh Gatekeeper context — no agent can do this; it needs a second machine or account. Once it passes, Unshifty is genuinely shippable to external users.

## How to start
- Copy `~/Applications/Unshifty.app` to a second Mac (AirDrop / USB), or log into a fresh macOS user account on this machine.
- Double-click the app — no "Apple cannot verify" dialog should appear.
- Quarantine shortcut if testing on the same machine: `xattr -w com.apple.quarantine "0083;$(printf '%x' $(date +%s));Unshifty;" ~/Applications/Unshifty.app` then double-click.
- Once it passes, draft a short release note (version, what it does, known limits) and share via direct download or DMG (TestFlight not set up).

## Done when
- App launches without any Gatekeeper prompt on a fresh-context machine or account.
- Release note or share link exists.
