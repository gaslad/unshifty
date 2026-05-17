# Status — Unshifty

**Last updated:** 2026-05-17
**Last session:** verified the DMG exists and is downloadable in a real browser,
but Hostinger CDN bot verification is blocking direct access and `curl`.

## Current state
- `main` is clean locally at `7820f02` (`v0.1.2`) and is ahead of `origin/main`
  by one commit.
- **https://unshifty.com live** with email-gated download (Loops) and
  LemonSqueezy checkout.
- **Trial + license gate committed locally** in `v0.1.2`: 3-day clock from
  first play, blocking overlay on expiry, LemonSqueezy license key activation.
- **DMG file exists and can be downloaded in-browser,** but the public URL is
  fronted by Hostinger CDN bot verification / reCAPTCHA.
- X 4-tweet thread saved to @gastontrussi drafts, unpublished.
- Reddit r/NewTubers post copy remains recoverable from prior handoff history.

## Recently verified (this session)
- `ssh -o ConnectTimeout=10 -o StrictHostKeyChecking=accept-new -i ~/.ssh/hostinger_awaken root@187.77.142.56 "uptime"`
  still fails with `Connection timed out during banner exchange`.
- `curl -I --max-time 20 https://unshifty.com/downloads/Unshifty.dmg`
  returned `HTTP/2 403` from `server: hcdn`.
- In Brave, visiting `https://unshifty.com/downloads/Unshifty.dmg` triggered
  Hostinger/Google bot verification; after solving reCAPTCHA, Brave opened a
  Save dialog (`unshifty.com wants to save`, default filename `Unshifty (1)`),
  proving the file is present and reachable for a browser session.
- Hostinger’s current support docs match this exactly: CDN “I’m under attack”
  mode shows the same browser-check page seen on the DMG URL.
- Dirty handoff-file state was checkpointed onto
  `codex/dirty-checkpoint-2026-05-17-1601` before this task branch started.

## Known issues / blockers
- **The main blocker is CDN challenging, not missing-file proof.** The DMG is
  there; the current issue is that direct requests are challenged by Hostinger
  CDN/reCAPTCHA, which is bad for a download URL and blocks non-browser checks.
- **SSH access to the Hostinger VPS is still blocked.** A TCP connection opens,
  but the SSH banner never arrives, so shell-side inspection is still
  unavailable.
- **Need to inspect Hostinger CDN security settings for `unshifty.com`.** The
  likely culprit is CDN security level and possibly “I’m under attack” mode.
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
