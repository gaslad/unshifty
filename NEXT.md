# Next — Unshifty

**Create a non-CDN download subdomain and repoint the site CTA to it.**

**Intelligence:** Medium
**Effort:** Medium
**Best-fit agent:** Codex or Claude Code — hPanel/browser-first, because SSH is still blocked here.

## Goal

Bypass Hostinger CDN for the DMG by serving it from a separate Hostinger
subdomain, then update the marketing site to use that direct hostname.

## Verified starting state

- In Hostinger hPanel, `Security level` for `unshifty.com` CDN was lowered from
  `Medium` to `Low` and then to `Essentially off` on 2026-05-17.
- In Brave, `https://unshifty.com/downloads/Unshifty.dmg` now opens the macOS
  Save dialog directly with no reCAPTCHA step.
- `curl -I --max-time 20 https://unshifty.com/downloads/Unshifty.dmg` still
  returns `HTTP/2 403` from `server: hcdn`, and a GET probe still receives an
  HTML response body.
- hPanel confirms the needed control points exist:
  `Websites → unshifty.com → Domains → Subdomains` and
  `Websites → unshifty.com → Files → File Manager`.
- Shared-hosting SSH to `u951967435@82.197.83.159:65002` also timed out during
  banner exchange from this session, so do not assume shell deploy is available.

## What to do next

1. In hPanel, open
   `Websites → unshifty.com → Domains → Subdomains`.

2. Create `download.unshifty.com` or `dl.unshifty.com`.
   - Prefer enabling `Custom folder for subdomain` if hPanel lets you point it
     at the existing DMG folder, so you do not need to duplicate the file.
   - If that is not possible, use `File Manager` to create the subdomain folder
     and place `Unshifty.dmg` there manually.

3. Once the subdomain resolves and serves the file, change the marketing-site
   constant in `/Users/gaston/Projects/unshifty-site/src/lib/constants.ts`:
   - from `https://unshifty.com/downloads/Unshifty.dmg`
   - to `https://download.unshifty.com/Unshifty.dmg` (or the exact working host)

4. Redeploy `/Users/gaston/Projects/unshifty-site` and retest from shell and browser:
   ```bash
   curl -I --max-time 20 https://download.unshifty.com/Unshifty.dmg
   ```
   and a normal browser visit to confirm both return the file without the
   Hostinger challenge page.

## Important context

- `main` already contains the trial/license work at local tag `v0.1.2`, so the
  blocker is distribution, not app-code commit state.
- The obvious CDN security-level control has already been exhausted:
  `Medium → Low → Essentially off`.
- The site repo that needs the URL swap is `/Users/gaston/Projects/unshifty-site`.
