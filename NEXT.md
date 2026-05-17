# Next — Unshifty

**Decide whether to keep Hostinger CDN in front of the DMG or bypass it.**

**Intelligence:** Low
**Effort:** Medium
**Best-fit agent:** Codex or Claude Code — shell-first, with possible human hPanel step.

## Goal

Choose the distribution path now that human-browser downloads work but
non-browser requests still get `HTTP/2 403` from `hcdn`.

## Verified starting state

- In Hostinger hPanel, `Security level` for `unshifty.com` CDN was lowered from
  `Medium` to `Low` and then to `Essentially off` on 2026-05-17.
- In Brave, `https://unshifty.com/downloads/Unshifty.dmg` now opens the macOS
  Save dialog directly with no reCAPTCHA step.
- `curl -I --max-time 20 https://unshifty.com/downloads/Unshifty.dmg` still
  returns `HTTP/2 403` from `server: hcdn`, and a GET probe still receives an
  HTML response body.

## What to do next

1. Decide which behavior matters for launch:
   - if “normal browser users can download” is sufficient, treat this as
     resolved and stop spending time on `curl`
   - if the DMG URL must also work for direct non-browser fetches, keep going

2. If non-browser fetches matter, choose one concrete path and execute it:
   - bypass Hostinger CDN for the DMG by pointing the site download button to a
     direct release asset URL that is known to return `200`
   - or inspect other Hostinger security / WAF / traffic-blocking layers and
     identify the exact product or rule still issuing the `hcdn` `403`

3. Retest from shell and browser after the chosen change:
   ```bash
   curl -I --max-time 20 https://unshifty.com/downloads/Unshifty.dmg
   ```
   and a normal browser visit to confirm whether the result is the same for
   both request types.

## Important context

- `main` already contains the trial/license work at local tag `v0.1.2`, so the
  blocker is distribution, not app-code commit state.
- SSH is still blocked, but it is no longer the critical path for proving the
  DMG exists.
- The obvious CDN security-level control has already been exhausted:
  `Medium → Low → Essentially off`.
