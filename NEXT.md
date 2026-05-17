# Next — Unshifty

**Deploy the ready `unshifty-site` patch through Hostinger and verify the live download button now points at the GitHub raw DMG URL.**

**Intelligence:** Medium
**Effort:** Medium
**Best-fit agent:** Codex or Claude Code — browser plus repo edits; Hostinger hPanel access is the blocker now, not the DMG origin.

## Goal

Finish the live-site side of the DMG bypass. The new direct-download origin is
already valid; the remaining work is publishing the prepared `unshifty-site`
change so `https://unshifty.com` stops sending users to Hostinger's challenged
download path.

## Verified starting state

- Public repo `https://github.com/gaslad/unshifty-downloads` now hosts
  `Unshifty.dmg`.
- `curl -I --max-time 20 https://raw.githubusercontent.com/gaslad/unshifty-downloads/main/Unshifty.dmg`
  returns `HTTP/2 200`.
- `/Users/gaston/Projects/unshifty-site/src/lib/constants.ts` was already
  changed locally to that GitHub raw URL, and `npm run build` succeeded.
- A minimal static upload bundle is ready at
  `/tmp/unshifty-site-download-url-patch.zip`.
- `/Users/gaston/Projects/unshifty-site` is still local-only at this point:
  `git status --short --branch` showed `## main...origin/main [ahead 2]` and
  `M src/lib/constants.ts`.
- Shared-hosting SSH to `u951967435@82.197.83.159:65002` still timed out during
  banner exchange, so do not assume shell deploy is available.
- Fresh automated Hostinger browser contexts now redirect to
  `auth.hostinger.com/login`, even after recovering cookies and local storage.

## What to do next

1. Pick a truly non-Hostinger origin for the DMG.
   Already done. Do **not** revisit the DMG-hosting choice unless the GitHub raw
   URL stops returning `200`.

2. Regain a real Hostinger hPanel session in Brave and use File Manager to push
   the prepared site patch into `unshifty.com`'s live `public_html`.
   The known hPanel route remains:
   `https://hpanel.hostinger.com/websites/unshifty.com/files/file-manager?redirectLocation=side_menu`

3. If hPanel File Manager is too unstable, use the authenticated session to
   extract any alternative deploy path Hostinger exposes, such as FTP-account
   details or another upload surface.

4. After the live publish, verify from shell that `https://unshifty.com`
   contains the GitHub raw DMG URL, then click the download button in a normal
   browser session to confirm the user path no longer touches Hostinger's DMG
   endpoint.

## Important context

- `main` already contains the trial/license work at local tag `v0.1.2`, so the
  blocker is still distribution, not app-code commit state.
- The Hostinger-side "download subdomain" idea is already disproven:
  `download.unshifty.com` still serves `403` to `curl`.
- The site repo that needs the eventual URL swap is
  `/Users/gaston/Projects/unshifty-site`, and that swap is already done
  locally.
- The likely blocker is stale/interactive Hostinger auth, not missing files.
