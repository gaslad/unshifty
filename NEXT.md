# Next — Unshifty

**Restore VPS access or use Hostinger-side console access, then clear the DMG 403.**

**Intelligence:** Low
**Effort:** Medium
**Best-fit agent:** Codex or Claude Code — shell-first, with possible human hPanel step.

## Goal

Get `https://unshifty.com/downloads/Unshifty.dmg` to return `HTTP/2 200` instead
of `403`.

## Verified starting state

- `ssh -o ConnectTimeout=10 -o StrictHostKeyChecking=accept-new -i ~/.ssh/hostinger_awaken root@187.77.142.56 "uptime"`
  still fails with:
  ```text
  Connection timed out during banner exchange
  Connection to 187.77.142.56 port 22 timed out
  ```
- `curl -I --max-time 20 https://unshifty.com/downloads/Unshifty.dmg` returned
  `HTTP/2 403` on 2026-05-17.

## What to do next

1. Regain server-side access.
   Use whichever path is available first:
   - normal SSH from Terminal once the ban is cleared, or
   - Hostinger browser console / emergency shell if SSH keeps stalling.

2. Once on the VPS, locate the live file and web root:
   ```bash
   ls -lh /var/www/html/downloads/Unshifty.dmg 2>/dev/null || find / -name 'Unshifty.dmg' 2>/dev/null | head -5
   ```

3. If the file exists, make it world-readable and the directory executable:
   ```bash
   chmod 644 /path/to/Unshifty.dmg
   chmod 755 /path/to/downloads
   ```

4. Re-test the public URL:
   ```bash
   curl -I https://unshifty.com/downloads/Unshifty.dmg
   ```
   Done means `HTTP/2 200`.

5. If the file is missing entirely, stop and queue a separate release/upload task:
   build a fresh signed DMG locally and upload it.

## Important context

- The SSH agent/socket path and Hostinger key setup are already in place; do not
  reconfigure SSH locally unless a new error proves that setup is wrong.
- `main` already contains the trial/license work at local tag `v0.1.2`, so the
  blocker is distribution, not app-code commit state.
- LemonSqueezy license key generation is still a separate human task in the LS UI.
