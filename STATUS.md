# Status — Unshifty

**Last updated:** 2026-05-25 22:33 AEST
**Last session:** reset the local license-gate defaults so the installed Unshifty app is no longer blocked by an expired trial.

## Current state
- Active branch is `codex/live-checkout-url`; `main` is at `883b7f4`.
- Latest commit is `f8c1270`, documenting the restored public DMG download repo and raw-GitHub 404 failure mode.
- Installed app identity check passed for `/Users/gaston/Applications/Unshifty.app`: bundle id `com.gaston.unshifty`, name `Unshifty`, build stamp `codex/live-checkout-url @ 0eef712 (2026-05-21 22:19)`.
- Local license defaults now show `license.key=<unset>` and `license.trialStartDate=2026-05-24 23:05:52 +0000`, which is a fresh local trial start rather than the expired `2026-05-17` value.
- Live marketing site still points at `https://raw.githubusercontent.com/gaslad/unshifty-downloads/main/Unshifty.dmg`, and the downloads repo is public again.

## Recently changed
- No source files changed in the license reset.
- `STATUS.md`, `NEXT.md`, and `_ACTIVITY.log` are being updated for handoff.
- UserDefaults for `com.gaston.unshifty` were changed with `/Users/gaston/Projects/_tools/bin/app-license-state`.
- `/Users/gaston/Applications/Unshifty.app` was quit and reopened once so `LicenseManager` reloaded the local defaults.

## Known issues / blockers
- LemonSqueezy store approval remains an external launch blocker.
- The working tree is dirty only because of this handoff update.
