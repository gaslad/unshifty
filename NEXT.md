# Next — Unshifty

**Re-check LemonSqueezy store approval and confirm checkout has moved out of test mode for launch.**

**Intelligence:** Low
**Effort:** Low
**Best-fit agent:** Codex — this is a narrow verification pass against known URLs and store status fields.

## Why
The first-run tutorial and editor cleanup/save flow QA are now complete. The
remaining launch blocker is still external store activation, so the next
highest-value step is to confirm whether LemonSqueezy has approved the store and
flipped checkout to live mode.

## How to start
- Open the public checkout URL:
  `https://unshifty.lemonsqueezy.com/checkout/buy/e4294980-74f7-45a4-aad8-8299ecbdeffb`.
- Confirm whether checkout payload values have changed from
  `test_mode: true`, `live_mode_enabled: false`, and `activation_status: in_review`.
- If still in review, record exact observed fields in `STATUS.md` with the new
  timestamp and keep app code unchanged.

## Done when
- Store status is confirmed as approved/live or still in review with exact field
  values captured.
- `STATUS.md` reflects the latest launch-gate state with concrete timestamped
  evidence.
