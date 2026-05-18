# Next — Unshifty

**Re-check LemonSqueezy store approval, then verify the live checkout leaves test mode and can sell a key-generating license.**

**Intelligence:** Low
**Effort:** Low
**Best-fit agent:** Codex or Claude Code — focused browser-assisted launch-readiness verification pass.

## Goal

Confirm whether LemonSqueezy has approved the Unshifty store. If approval has
landed, complete the live checkout verification path; if it still has not
landed, record the external approval blocker without changing app code.

## What to do next

1. In the LemonSqueezy dashboard or public checkout payload, confirm whether
   store `375001` has moved from `activation_status: in_review` to an approved
   live state.
2. Confirm `live_mode_enabled` becomes true and the checkout payload no longer
   reports `test_mode: true`.
3. Re-check the live checkout URL:
   `https://unshifty.lemonsqueezy.com/checkout/buy/e4294980-74f7-45a4-aad8-8299ecbdeffb`
4. If the store is still in review, do not edit app code; update `STATUS.md`
   with the exact current state and consider contacting LemonSqueezy support
   from the setup Help link.

## Important context

- Product `1053707` is already configured correctly: `Generate license keys`
  is enabled, activation limit is `5`, and storefront visibility is on.
- The remaining LemonSqueezy issue is store-level activation, not app-side
  license code or product-level key issuance.
- Re-check at 2026-05-18 20:14 AEST still showed `test_mode: true`,
  `live_mode_enabled: false`, `kyc_status: verified`, and
  `activation_status: in_review`.
