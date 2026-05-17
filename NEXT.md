# Next — Unshifty

**Move the DMG to a true non-Hostinger origin and repoint the site only after `curl` gets `200`.**

**Intelligence:** Medium
**Effort:** Medium
**Best-fit agent:** Codex or Claude Code — browser plus repo edits; do not repoint the site to `download.unshifty.com` yet.

## Goal

Finish the DMG bypass for real by moving the file to an origin that does not
sit behind Hostinger's `hcdn` browser check, then update the marketing site to
use that URL.

## Verified starting state

- In Hostinger hPanel, `Security level` for `unshifty.com` CDN was already
  lowered from `Medium` to `Low` and then to `Essentially off`.
- `download.unshifty.com` now exists and maps to
  `/home/u951967435/domains/unshifty.com/public_html/downloads`.
- hPanel shows `download.unshifty.com` SSL as `Lifetime SSL` / `Active`.
- In Brave, reloading `https://download.unshifty.com/Unshifty.dmg` reaches
  Hostinger's short browser-check page and then opens the macOS Save dialog.
- `curl -Iv --max-time 20 https://download.unshifty.com/Unshifty.dmg` still
  returns `HTTP/2 403` from `server: hcdn`.
- Shared-hosting SSH to `u951967435@82.197.83.159:65002` also timed out during
  banner exchange from this session, so do not assume shell deploy is available.

## What to do next

1. Pick a truly non-Hostinger origin for the DMG.
   Good candidates:
   - a public GitHub release asset from a public repo
   - Cloudinary / S3 / R2 / another object store with direct file delivery
   - any host where `curl` gets the binary without Hostinger challenge HTML

2. Upload `Unshifty.dmg` there and confirm the final public URL returns the file from shell:
   ```bash
   curl -I --max-time 20 https://<final-host>/Unshifty.dmg
   ```

3. Only after shell validation is clean, change
   `/Users/gaston/Projects/unshifty-site/src/lib/constants.ts` from
   `https://unshifty.com/downloads/Unshifty.dmg` to the exact working URL.

4. Redeploy `/Users/gaston/Projects/unshifty-site` and retest from shell and browser.

## Important context

- `main` already contains the trial/license work at local tag `v0.1.2`, so the
  blocker is distribution, not app-code commit state.
- The obvious Hostinger-side controls have already been exhausted:
  `Medium → Low → Essentially off`, plus a dedicated `download.unshifty.com`
  subdomain mapped straight to the DMG folder.
- Do not treat `download.unshifty.com` as a finished solution yet; it still
  shows Hostinger browser-check behavior and `curl` still gets `403`.
- The site repo that needs the eventual URL swap is `/Users/gaston/Projects/unshifty-site`.
