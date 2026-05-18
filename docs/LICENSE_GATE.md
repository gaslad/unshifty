# License Gate

## Core files

- `Sources/Unshifty/LicenseManager.swift`
- `Sources/Unshifty/LicenseGateView.swift`

## Current behavior

- Trial length: `3` days
- Trial start key: `license.trialStartDate`
- License key storage: `license.key`
- Bundle id for `defaults`: `com.gaston.unshifty`
- Checkout URL lives in `LicenseManager.checkoutURL`
- Activation request uses `POST https://api.lemonsqueezy.com/v1/licenses/activate`
  with `Accept: application/json` and
  `Content-Type: application/x-www-form-urlencoded`

`LicenseManager` treats the app as unlocked when `license.key` is present in
`UserDefaults`. The trial begins on first real playback via `recordFirstPlay()`
and the gate blocks interaction once `trialDaysRemaining == 0` and no stored
license key exists.

## Activation failure states

- Invalid key: `License key not found. Check your receipt email.`
- Activation limit reached: `This license key has reached its activation limit.`
- Network failure: `Could not connect. Check your internet and try again.`

The activation-limit case is triggered when LemonSqueezy returns HTTP `422`
with an error containing `activation limit`.

## Global helper

Reusable license/trial state tooling lives in `_tools`, not this repo:

```text
/Users/gaston/Projects/_tools/bin/app-license-state
```

Use it to inspect or reset Unshifty's `UserDefaults` state during license-gate
debugging.

### Common commands

```sh
/Users/gaston/Projects/_tools/bin/app-license-state \
  --bundle-id com.gaston.unshifty \
  --trial-key license.trialStartDate \
  --license-key license.key \
  show

/Users/gaston/Projects/_tools/bin/app-license-state \
  --bundle-id com.gaston.unshifty \
  --trial-key license.trialStartDate \
  --license-key license.key \
  fresh-trial

/Users/gaston/Projects/_tools/bin/app-license-state \
  --bundle-id com.gaston.unshifty \
  --trial-key license.trialStartDate \
  --license-key license.key \
  expired-trial
```

After changing defaults state, relaunch the app. `LicenseManager` reads the
stored values at init time.

If the next question is whether the installed app is actually the build you
expected to test, use the global identity helper:

```text
/Users/gaston/Projects/_tools/bin/app-build-identity-check
```
