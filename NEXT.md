# Next — Unshifty

**Finish the LemonSqueezy launch path by getting the Unshifty store out of test mode and confirming the live checkout can actually sell a key-generating license.**

**Intelligence:** Medium
**Effort:** Medium
**Best-fit agent:** Codex or Claude Code — focused browser-assisted launch-readiness verification pass.

## Goal

Clear the remaining LemonSqueezy operational blocker so the live marketing site
is pointing at a checkout flow that can complete a real paid purchase and issue
a usable license key.

## What to do next

1. In the authenticated LemonSqueezy dashboard, resolve the store activation
   state that still shows `Test mode` / `activation_status: in_review`.
2. Confirm `live_mode_enabled` becomes true for store `375001`.
3. Re-check the live checkout URL
   `https://unshifty.lemonsqueezy.com/checkout/buy/e4294980-74f7-45a4-aad8-8299ecbdeffb`
   once the store is live and verify the flow is no longer test-only.
4. Rewrite `STATUS.md` with the exact remaining launch blockers after that
   live-mode check.

## Important context

- Product `1053707` is already configured correctly: `Generate license keys`
  is enabled, activation limit is `5`, and storefront visibility is on.
- The remaining LemonSqueezy issue is store-level activation, not app-side
  license code or product-level key issuance.
