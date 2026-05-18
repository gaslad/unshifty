# Next — Unshifty

**Verify LemonSqueezy is launch-safe by enabling license-key generation in the live product settings and confirming the checkout flow can actually deliver a key.**

**Intelligence:** Medium
**Effort:** Medium
**Best-fit agent:** Codex or Claude Code — focused browser-assisted product-settings verification pass.

## Goal

Remove the remaining launch blocker where a paid customer could complete
checkout but never receive a usable license key because the LemonSqueezy
product setting is off or unverified.

## What to do next

1. Open the live Unshifty LemonSqueezy product settings and confirm
   `Generate license keys` is enabled for the sold product.
2. If it is off, enable it and record the exact setting path and result in
   `STATUS.md`.
3. Verify the surrounding checkout/license flow is consistent with the app
   assumptions in `docs/LICENSE_GATE.md`.
4. Rewrite `STATUS.md` with the exact remaining licensing blockers after that
   live settings check.

## Important context

- The app-side activation-limit handling task is complete on
  `codex/license-state-tooling`, with `swift test` green.
- The marketing-site Loops gate is already fixed and deployed; the remaining
  licensing risk is operational, not the signup form path.
