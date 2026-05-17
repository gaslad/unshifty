# Next — Unshifty

**Fix LemonSqueezy activation-limit handling so HTTP 422 "too many activations" does not surface as "key not found."**

**Intelligence:** Medium
**Effort:** Medium
**Best-fit agent:** Codex or Claude Code — app-code error-path work in
`LicenseManager` / `LicenseGateView`, with targeted local validation.

## Goal

Make activation failures truthful. When LemonSqueezy returns HTTP 422 for an
already-maxed-out license, Unshifty should show a specific "activation limit
reached" message instead of collapsing that case into the current generic "key
not found" failure.

## Verified starting state

- `https://raw.githubusercontent.com/gaslad/unshifty-downloads/main/Unshifty.dmg`
  is now the live site target in a real Brave session.
- Hostinger `Deployments` already shows `unshifty-site` commit `848d0ae` as
  `Completed` and `Current`, so do not spend the next session on the marketing
  site or DMG-hosting path unless something regresses.
- `STATUS.md` still records that LemonSqueezy HTTP 422 activation failures are
  currently surfaced to the user as "key not found."
- The relevant app files are:
  `Sources/Unshifty/LicenseManager.swift` and
  `Sources/Unshifty/LicenseGateView.swift`.

## What to do next

1. Read the LemonSqueezy activation path in `LicenseManager` and identify where
   HTTP 422 responses are flattened into the generic invalid-key state.

2. Introduce a distinct activation-limit failure state that preserves the
   normal invalid-key behavior for actual bad keys.

3. Update the user-facing license gate copy so the activation-limit case tells
   the buyer what happened and what to do next.

4. Run the narrowest available validation for this flow and update handoff
   files with the exact new behavior.

## Important context

- Distribution is no longer the blocker; the marketing-site DMG bypass is live.
- Keep the task scoped to activation-limit handling only. Do not widen into
  new LemonSqueezy product settings, checkout copy, or email routing work in
  the same session.
