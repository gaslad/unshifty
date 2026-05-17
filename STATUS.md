# Status — Unshifty

**Last updated:** 2026-05-17
**Last session:** confirmed the CDN-free bypass path is a separate Hostinger
subdomain, but this session could not complete it because shared-hosting SSH
also times out during banner exchange and hPanel automation was unstable.

## Current state
- `main` is clean locally at `7820f02` (`v0.1.2`) and is ahead of `origin/main`
  by one commit.
- **https://unshifty.com live** with email-gated download (Loops) and
  LemonSqueezy checkout.
- **Trial + license gate committed locally** in `v0.1.2`: 3-day clock from
  first play, blocking overlay on expiry, LemonSqueezy license key activation.
- **DMG file exists and now opens directly in a browser,** but non-browser
  requests to the same URL still receive Hostinger's JS challenge / `HTTP/2 403`
  from `server: hcdn`.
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
- Dirty handoff-file state was checkpointed onto
  `codex/dirty-checkpoint-2026-05-17-1601` before this task branch started.

## Known issues / blockers
- **Browser delivery is now working; machine-style access is not.** The DMG is
  there and downloads directly in Brave, but `hcdn` still returns `403` to
  `curl` even with CDN security set to `Essentially off`.
- **The most credible bypass is now a non-CDN subdomain.** The likely path is
  `download.unshifty.com` (or similar) pointed at the existing DMG folder, then
  repoint the marketing-site constant away from `https://unshifty.com/downloads/Unshifty.dmg`.
- **SSH access to the Hostinger VPS is still blocked.** A TCP connection opens,
  but the SSH banner never arrives, so shell-side inspection is still
  unavailable.
- **Shared-hosting SSH is also blocked from this session.** That prevented
  creating or inspecting the bypass path from shell even though the correct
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
