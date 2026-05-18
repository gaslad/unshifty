# Next — Unshifty

**Land activation-limit handling for LemonSqueezy license activation so repeat installs fail gracefully instead of trapping users at the gate.**

**Intelligence:** Medium
**Effort:** Medium
**Best-fit agent:** Codex or Claude Code — focused app-side licensing behavior pass.

## Goal

Handle LemonSqueezy activation-limit responses in the native app so a user who
hits the provider's device cap gets a clear recovery path instead of a generic
failed activation state.

## What to do next

1. Reproduce the current activation-limit response path from
   `LicenseManager` / `LicenseGateView` using the documented LemonSqueezy
   activation flow.
2. Implement explicit handling for LemonSqueezy's activation-limit response
   payload and present a user-facing explanation with the right next step.
3. Add or update targeted tests around license activation error handling.
4. Run the required validation for the touched area and record the exact result
   in `STATUS.md`.

## Important context

- The Loops signup gate task is complete: `unshifty-site` `main` now uses the
  public Loops form endpoint, and real probe submissions reached Loops.
- Bundle id remains `com.gaston.unshifty`, and trial/license defaults keys stay
  `license.trialStartDate` and `license.key`.
