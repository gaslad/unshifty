# Status — Unshifty

**Last updated:** 2026-05-17
**Last session:** created `download.unshifty.com` pointed at the live DMG
folder and verified SSL there, but the subdomain is still behind Hostinger's
edge browser-check logic so it is not a true CDN bypass yet.

## Current state
- `main` is clean locally at `7820f02` (`v0.1.2`) and is ahead of `origin/main`
  by one commit.
- **https://unshifty.com live** with email-gated download (Loops) and
  LemonSqueezy checkout.
- **Trial + license gate committed locally** in `v0.1.2`: 3-day clock from
  first play, blocking overlay on expiry, LemonSqueezy license key activation.
- **DMG file exists on both the main path and the new subdomain.**
  `https://unshifty.com/downloads/Unshifty.dmg` still opens directly in Brave,
  and `https://download.unshifty.com/Unshifty.dmg` now reaches a Save dialog
  after Hostinger's short browser check.
- X 4-tweet thread saved to @gastontrussi drafts, unpublished.
- Reddit r/NewTubers post copy remains recoverable from prior handoff history.

## Recently verified (this session)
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
- Dirty handoff-file state was checkpointed onto
  `codex/dirty-checkpoint-2026-05-17-1601` before this task branch started.

## Known issues / blockers
- **Browser delivery works; machine-style access still does not.** Both the
  main domain and `download.unshifty.com` can reach the file in Brave, but
  `hcdn` still returns `403` to `curl`.
- **The new subdomain is not a true bypass.** It has valid SSL and the right
  folder mapping, but Hostinger still inserts its browser check, so repointing
  the site to `download.unshifty.com` would not remove the edge challenge.
- **SSH access to the Hostinger VPS is still blocked.** A TCP connection opens,
  but the SSH banner never arrives, so shell-side inspection is still
  unavailable.
- **Shared-hosting SSH is also blocked from this session.** That prevented
  inspecting the new subdomain path from shell even though the correct
  Hostinger key is loaded locally.
- **hello@unshifty.com not routed.** hPanel → Emails → Forwarders → add
  `hello@unshifty.com` → personal inbox.
- **LemonSqueezy license keys not enabled.** Products → Unshifty → Settings →
  `Generate license keys` ON before any buyer can receive a key.
- **Activation limit handling weak.** HTTP 422 from LS (too many activations)
  still surfaces as "key not found"; this needs a distinct error path later.
- **Announcements unpublished.** X thread and Reddit post drafted, not live.

## 1Password / SSH agent note

Computer-use MCP is blocked from opening or requesting access to 1Password by a
global hook in `~/.claude/settings.json`. The 1Password SSH agent socket at
`~/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock` is still the
expected signing path for SSH from Terminal/Codex.
