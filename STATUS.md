# Status — Unshifty

**Last updated:** 2026-05-17
**Last session:** attempted the queued Hostinger VPS / DMG permissions task;
SSH is still blocked at banner exchange and the public DMG URL still returns 403.

## Current state
- `main` is clean locally at `7820f02` (`v0.1.2`) and is ahead of `origin/main`
  by one commit.
- **https://unshifty.com live** with email-gated download (Loops) and
  LemonSqueezy checkout.
- **Trial + license gate committed locally** in `v0.1.2`: 3-day clock from
  first play, blocking overlay on expiry, LemonSqueezy license key activation.
- **DMG download is still blocked publicly.**
  `curl -I https://unshifty.com/downloads/Unshifty.dmg` returned `HTTP/2 403`
  on 2026-05-17.
- X 4-tweet thread saved to @gastontrussi drafts, unpublished.
- Reddit r/NewTubers post copy remains recoverable from prior handoff history.

## Recently verified (this session)
- `ssh -o ConnectTimeout=10 -o StrictHostKeyChecking=accept-new -i ~/.ssh/hostinger_awaken root@187.77.142.56 "uptime"`
  still fails with `Connection timed out during banner exchange`.
- `curl -I --max-time 20 https://unshifty.com/downloads/Unshifty.dmg`
  returned `HTTP/2 403` from `server: hcdn`.
- Dirty handoff-file state was checkpointed onto
  `codex/dirty-checkpoint-2026-05-17-1601` before this task branch started.

## Known issues / blockers
- **SSH access to the Hostinger VPS is still blocked.** A TCP connection opens,
  but the SSH banner never arrives, so the repo task could not verify file path
  or permissions on the server itself.
- **DMG path/permissions remain unverified server-side.** Live evidence is still
  only the public `403`, not a confirmed filesystem path.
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
