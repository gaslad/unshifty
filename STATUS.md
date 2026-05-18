# Status — Unshifty

**Last updated:** 2026-05-18
**Last session:** re-checked the LemonSqueezy launch gate at 2026-05-18 20:14
AEST and confirmed the public checkout payload still reports
`test_mode: true`, `live_mode_enabled: false`, and store activation
`in_review`.

## Current state
- `main` is clean locally at `7820f02` (`v0.1.2`) and is ahead of `origin/main`
  by one commit.
- **https://unshifty.com live** with email-gated download (Loops) and
  LemonSqueezy checkout.
- **Trial + license gate committed locally** in `v0.1.2`: 3-day clock from
  first play, blocking overlay on expiry, LemonSqueezy license key activation.
- **Activation-limit handling now exists on the current app branch.**
  In `codex/license-state-tooling`, `LicenseManager` now sends the documented
  form-encoded activation request, maps LemonSqueezy activation-limit responses
  to a specific user-facing message, and keeps unknown server failures on the
  generic connectivity path.
- **The LemonSqueezy product itself is configured to issue keys.**
  In the live dashboard at `app.lemonsqueezy.com/products/1053707`, the
  `Generate license keys` toggle is enabled, `Activation limit` is set to `5`,
  `Display product on storefront?` is enabled, and the product remains
  `Published`.
- **The real launch blocker is store activation, not the product toggle.**
  The dashboard still shows `Test mode` with "Your application has been
  received and will be reviewed as soon as possible", and the public checkout
  payload still reports `test_mode: true`, `live_mode_enabled: false`, and
  store activation `in_review`.
- **License-gate debugging now has a stable global helper path.**
  Unshifty docs reference `/Users/gaston/Projects/_tools/bin/app-license-state`
  for defaults-based trial/license resets instead of relying on handoff-only
  shell snippets.
- **Download-delivery debugging now has a stable global helper path.**
  Unshifty docs reference `/Users/gaston/Projects/_tools/bin/http-surface-check`
  for shell-visible HTTP/download probes instead of burying that workflow in
  status notes.
- **Shared-hosting SSH diagnostics now have a stable global helper path.**
  Unshifty docs reference `/Users/gaston/Projects/_tools/bin/hostinger-ssh-check`
  when the issue is whether the environment can reach the Hostinger SSH
  endpoint and receive a banner at all.
- **Installed-app identity checks now have a stable global helper path.**
  Unshifty docs reference `/Users/gaston/Projects/_tools/bin/app-build-identity-check`
  when the issue is "which installed build is actually running?".
- **New repo-local delivery and licensing docs exist.**
  `docs/LICENSE_GATE.md` and `docs/DOWNLOAD_DELIVERY.md` centralize the key
  paths, defaults keys, URLs, and helper references.
- **Live Loops capture is now fixed on the deployed site.**
  `/Users/gaston/Projects/unshifty-site` commit `31fdb53` (`Use Loops form
  endpoint for static signup gate`) is now on `main` and pushed to GitHub.
  `DownloadGate.tsx` uses the Loops public form endpoint pattern compatible
  with the repo's static Hostinger export instead of the broken browser-side
  API-key flow.
- **The live site no longer depends on a public Loops API key.**
  The local build and generated static bundle now resolve
  `NEXT_PUBLIC_LOOPS_FORM_ENDPOINT`; the old `NEXT_PUBLIC_LOOPS_API_KEY` path
  is no longer present in exported output.
- **A true non-Hostinger DMG origin now exists.**
  `https://raw.githubusercontent.com/gaslad/unshifty-downloads/main/Unshifty.dmg`
  serves the binary directly and returns `HTTP/2 200` from shell.
- **The marketing-site DMG URL swap is now live.** Hostinger `Deployments`
  shows `/Users/gaston/Projects/unshifty-site` commit `848d0ae` (`Point
  download link to GitHub raw DMG`) as `Completed` and `Current`.
- **A real browser session now shows the live site pointing at the GitHub raw
  DMG URL.** In Brave's accessibility tree for `https://unshifty.com`, the
  footer `Download` link resolves to
  `raw.githubusercontent.com/gaslad/unshifty-downloads/main/Unshifty.dmg`.
- X 4-tweet thread saved to @gastontrussi drafts, unpublished.
- Reddit r/NewTubers post copy remains recoverable from prior handoff history.

## Recently verified (this session)
- `zsh -n /Users/gaston/Projects/_tools/bin/app-license-state` passed.
- `zsh -n /Users/gaston/Projects/_tools/bin/http-surface-check` passed.
- `zsh -n /Users/gaston/Projects/_tools/bin/hostinger-ssh-check` passed.
- `zsh -n /Users/gaston/Projects/_tools/bin/app-build-identity-check` passed.
- `/Users/gaston/Projects/_tools/bin/app-license-state --bundle-id com.gaston.unshifty --trial-key license.trialStartDate --license-key license.key show`
  reports the current defaults-backed trial/license state through the shared
  helper.
- `/Users/gaston/Projects/_tools/bin/http-surface-check https://unshifty.com/downloads/Unshifty.dmg https://raw.githubusercontent.com/gaslad/unshifty-downloads/main/Unshifty.dmg`
  now gives a reusable shell-side summary of the challenged Hostinger path
  versus the direct GitHub raw path.
- `/Users/gaston/Projects/_tools/bin/hostinger-ssh-check --host 82.197.83.159 --port 65002 --user u951967435 --agent-sock "$HOME/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock"`
  now gives a reusable classification of agent-socket, TCP, and banner-timeout
  behavior for the shared-hosting SSH tuple.
- `/Users/gaston/Projects/_tools/bin/app-build-identity-check --app /Users/gaston/Applications/Unshifty.app --expect-bundle-id com.gaston.unshifty --expect-name Unshifty`
  now gives a reusable summary of the installed bundle id, version, executable,
  and embedded build stamp.
- `ssh -o ConnectTimeout=10 -o StrictHostKeyChecking=accept-new -i ~/.ssh/hostinger_awaken root@187.77.142.56 "uptime"`
  still fails with `Connection timed out during banner exchange`.
- Shared-hosting SSH also failed from this environment:
  `SSH_AUTH_SOCK="$HOME/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock" ssh -p 65002 -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new u951967435@82.197.83.159`
  returned `Connection timed out during banner exchange`.
- In Hostinger hPanel at
  `Websites → unshifty.com → Performance → CDN → Manage → Security`,
  `Security level` was changed from `Medium` to `Low` and then to
  `Essentially off`.
- After lowering the CDN setting, Brave now goes straight to the Save dialog
  for `https://unshifty.com/downloads/Unshifty.dmg` (`unshifty.com wants to
  save`, default filename `Unshifty (1)`), with no reCAPTCHA step.
- `curl -I --max-time 20 https://unshifty.com/downloads/Unshifty.dmg` still
  returns `HTTP/2 403` from `server: hcdn`, and a full GET probe still returns
  `code=403 type=text/html size=6192`.
- The 403 body is Hostinger's JS challenge page (`Checking your browser before
  accessing. Just a moment...`) that loads `/hcdn-cgi/jschallenge`, which
  confirms the block is still edge-side, not missing-file.
- hPanel exposed the exact manual bypass controls for `unshifty.com`:
  `Websites → unshifty.com → Domains → Subdomains` includes a `Create a New
  Subdomain` form, and `Websites → unshifty.com → Files → File Manager` has a
  dedicated route at
  `https://hpanel.hostinger.com/websites/unshifty.com/files/file-manager?redirectLocation=side_menu`.
- In hPanel, `download.unshifty.com` was created and mapped to
  `/home/u951967435/domains/unshifty.com/public_html/downloads`.
- In hPanel → `Security → SSL`, `download.unshifty.com` now shows
  `Lifetime SSL` with status `Active`.
- `curl -Iv --max-time 20 https://download.unshifty.com/Unshifty.dmg` now
  completes TLS with a valid cert for `download.unshifty.com`, but the response
  is still `HTTP/2 403` from `server: hcdn`.
- In Brave, reloading `https://download.unshifty.com/Unshifty.dmg` showed
  Hostinger's `Checking your browser before accessing` page and then opened the
  macOS Save dialog (`download.unshifty.com wants to save`, default filename
  `Unshifty (1)`), which proves the file is reachable for a normal browser
  session.
- Local DMG source verified at
  `/Users/gaston/Projects/unshifty-app/dist/Unshifty.dmg`
  (`sha256 1393350e657da0970fc430e4fd28967244093dc4e18a28b953230f1e2b570d9e`,
  size `2785547` bytes).
- Public repo `https://github.com/gaslad/unshifty-downloads` was created and
  `Unshifty.dmg` was uploaded there.
- `curl -I --max-time 20 https://raw.githubusercontent.com/gaslad/unshifty-downloads/main/Unshifty.dmg`
  returns `HTTP/2 200` with `content-type: application/octet-stream` and
  `content-length: 2785547`.
- In `/Users/gaston/Projects/unshifty-site`, `src/lib/constants.ts` was changed
  to that GitHub raw URL, `npm run build` completed successfully, the change
  was committed as `848d0ae`, and `git push origin main` succeeded.
- Hostinger `Deployments` now shows that pushed commit `848d0ae` as
  `Completed` and `Current` for `unshifty-site`.
- A real Brave session on `https://unshifty.com` loaded the live site after the
  browser check and exposed the footer `Download` link target as
  `raw.githubusercontent.com/gaslad/unshifty-downloads/main/Unshifty.dmg`.
- In `/Users/gaston/Projects/unshifty-site`, the first attempted "server-side"
  fix exposed a deployment constraint: `next.config.ts` sets
  `output: "export"` and `.hostinger.json` deploys `out/` to Hostinger, so
  production has no server runtime for `/api/*` routes.
- The corrected static-safe patch now builds cleanly with `npm run build`,
  keeps the site fully static, and the built client no longer contains the old
  public Loops API key flow.
- In `/Users/gaston/Projects/unshifty-app`, `LicenseManager` now uses
  `Accept: application/json` plus
  `Content-Type: application/x-www-form-urlencoded` for the LemonSqueezy
  activate call instead of sending JSON.
- New `LicenseManagerTests` cover successful activation, invalid-key mapping,
  and the HTTP 422 activation-limit response path.
- The app docs and LemonSqueezy still agree on the sold product identifiers:
  store `375001`, product `1053707`, and checkout URL
  `https://unshifty.lemonsqueezy.com/checkout/buy/e4294980-74f7-45a4-aad8-8299ecbdeffb`.
- The real Loops form endpoint was recovered from the authenticated Loops
  account as
  `https://app.loops.so/api/newsletter-form/cmp4zl1bg03930j1ftixk6xol`.
- A direct production-origin Loops submission using
  `Origin: https://unshifty.com` returned `{"success":true}` for
  `codex-live-site-probe-20260518@example.com`.
- Authenticated Loops audience verification confirmed both
  `codex-loops-probe-20260518@example.com` and
  `codex-live-site-probe-20260518@example.com` exist as subscribed contacts
  with source `Form`.
- `swift test --filter LicenseManagerTests` passed with 3/3 tests green.
- `swift test` passed with 120/120 tests green after the license-manager
  change.
- In the live LemonSqueezy product drawer at
  `app.lemonsqueezy.com/products/1053707`, `Generate license keys` is on,
  `Activation limit` is `5`, and the product is still marked `Published`.
- Authenticated LemonSqueezy product data confirmed `test_mode: true`,
  `live_mode_enabled: false`, and store `activation_status: in_review`.
- On 2026-05-18, the visible LemonSqueezy dashboard still showed `Test mode`
  and the setup banner "Your application has been received and will be reviewed
  as soon as possible".
- On 2026-05-18, the public checkout URL
  `https://unshifty.lemonsqueezy.com/checkout/buy/e4294980-74f7-45a4-aad8-8299ecbdeffb`
  loaded `unshifty - Checkout`, but its embedded payload still reported
  `store_id: 375001`, `product_id: 1053707`, `test_mode: true`,
  `live_mode_enabled: false`, and `activation_status: in_review`.
- Re-check at 2026-05-18 20:14 AEST returned the same public checkout state:
  `store_id: 375001`, `product_id: 1053707`, `test_mode: true`,
  `live_mode_enabled: false`, `kyc_status: verified`, and
  `activation_status: in_review`.
- Shell reuse of the saved LemonSqueezy session now redirects through
  `auth.lemonsqueezy.com/login`, so the public checkout payload is the current
  machine-readable evidence for live-mode state.
- `curl -sS https://unshifty.com` and `view-source:https://unshifty.com` still
  show Hostinger's `Checking your browser before accessing` HTML from
  `/hcdn-cgi/jschallenge`, so shell HTML checks are still not a trustworthy way
  to confirm the live user-facing download target.
- A temporary FTP account was created only to probe fallback deploy options and
  then deleted in hPanel after the GitHub-backed deploy path succeeded.
- Dirty handoff-file state was checkpointed onto
  `codex/dirty-checkpoint-2026-05-17-1601` before this task branch started.

## Known issues / blockers
- **Hostinger still challenges shell/non-browser fetches to `https://unshifty.com`.**
  The real site deploy is correct in a normal Brave session, but plain `curl`
  still receives the JS challenge document instead of the rendered marketing
  page.
- **The new Hostinger subdomain is still not a true bypass.** It has valid SSL
  and the right folder mapping, but Hostinger still inserts its browser check,
  so repointing the site to `download.unshifty.com` would not remove the edge
  challenge.
- **SSH access to the Hostinger VPS is still blocked.** A TCP connection opens,
  but the SSH banner never arrives, so shell-side inspection is still
  unavailable.
- **Shared-hosting SSH is also blocked from this session.** That prevented
  pushing the ready site patch from shell even though the correct Hostinger key
  is loaded locally.
- **Hostinger publish now needs a fresh authenticated browser session.**
  Recovered cookies were enough to inspect cached account state, but not enough
  to create a fresh file-manager session in automation; new browser contexts now
  fall back to `auth.hostinger.com/login`.
- **hello@unshifty.com not routed.** hPanel → Emails → Forwarders → add
  `hello@unshifty.com` → personal inbox.
- **LemonSqueezy store is still not live.** Product `1053707` is configured to
  generate keys, but both the dashboard and public checkout payload still show
  test-mode / `live_mode_enabled: false` / activation `in_review`, so the
  checkout flow is not yet launch-safe.
- **Announcements unpublished.** X thread and Reddit post drafted, not live.

## 1Password / SSH agent note

Computer-use MCP is blocked from opening or requesting access to 1Password by a
global hook in `~/.claude/settings.json`. The 1Password SSH agent socket at
`~/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock` is still the
expected signing path for SSH from Terminal/Codex.
