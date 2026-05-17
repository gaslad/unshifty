# Next — Unshifty

**Disable Hostinger CDN bot verification for the DMG download path.**

**Intelligence:** Low
**Effort:** Medium
**Best-fit agent:** Codex or Claude Code — shell-first, with possible human hPanel step.

## Goal

Get `https://unshifty.com/downloads/Unshifty.dmg` to load without Hostinger’s
browser-check / reCAPTCHA wall.

## Verified starting state

- `curl -I --max-time 20 https://unshifty.com/downloads/Unshifty.dmg` returned
  `HTTP/2 403` on 2026-05-17.
- In a real Brave session, the same URL showed Hostinger / reCAPTCHA bot
  verification. After solving it, Brave opened a save dialog for `Unshifty`,
  which means the file exists and the problem is the challenge layer.
- Hostinger’s official CDN docs say the “I’m under attack” mode produces the
  exact “Checking your browser before accessing. Just a moment…” page seen here.

## What to do next

1. Open Hostinger hPanel for the actual `unshifty.com` website.

2. Go to `Websites → Dashboard → Performance → CDN → Manage → Security`.

3. Check the current CDN security level:
   - if `I’m under attack!` is enabled, turn it off immediately
   - if the level is `High`, lower it to `Medium`, `Low`, or `Essentially off`
     and retest the DMG URL

4. Retest in both modes:
   ```bash
   curl -I https://unshifty.com/downloads/Unshifty.dmg
   ```
   and a normal browser visit to confirm the download starts without reCAPTCHA.

5. If CDN settings are already low/off but the challenge persists, inspect any
   other Hostinger-side security layers for the site and note the exact toggle
   or product name before changing anything else.

## Important context

- `main` already contains the trial/license work at local tag `v0.1.2`, so the
  blocker is distribution, not app-code commit state.
- SSH is still blocked, but it is no longer the critical path for proving the
  DMG exists.
- The exact Hostinger support pages used here were:
  - Hostinger CDN: Security Levels
  - Hostinger CDN: The Under Attack Mode
