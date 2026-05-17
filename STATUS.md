# Status — Unshifty

**Last updated:** 2026-05-14
**Last session:** Full payment + trial-unlock flow wired across site and app.

## Current state
- `main` — unshifty-app changes uncommitted (LicenseManager, LicenseGateView, AGENTS.md, LEARNINGS.md). Site changes deployed but not committed.
- **https://unshifty.com live** with email-gated download (Loops) and LemonSqueezy checkout.
- **Trial + license gate shipped** in app: 3-day clock from first play, blocking overlay on expiry, LemonSqueezy license key activation.
- **DMG** served from `unshifty.com/downloads/Unshifty.dmg` (Hostinger) — no longer linked to GitHub.
- X 4-tweet thread saved to @gastontrussi drafts, unpublished.
- Reddit r/NewTubers post copy in NEXT.md, unpublished.

## Recently changed (unshifty-app — uncommitted)
- `Sources/Unshifty/LicenseManager.swift` — new. Trial tracking + LemonSqueezy activation API.
- `Sources/Unshifty/LicenseGateView.swift` — new. Blocking overlay on trial expiry.
- `Sources/Unshifty/UnshiftyApp.swift` — added `LicenseManager` as `@StateObject` + env object.
- `Sources/Unshifty/ContentView.swift` — added gate overlay + `recordFirstPlay` on `.onChange(of: playback.isPlaying)`.
- `AGENTS.md` — Licensing System section + domain table row added.
- `LEARNINGS.md` — three new entries (LS API, background task exit codes, 1Password agent drops).

## Recently changed (unshifty-site — deployed, uncommitted)
- `src/lib/constants.ts` — `CHECKOUT_URL` added; `DOWNLOAD_URL` changed to Hostinger path.
- `src/components/KeycapButton.tsx` — optional `href` prop.
- `src/components/DownloadGate.tsx` — new. Email capture modal → Loops API → download.
- `src/components/sections/Pricing.tsx` — CTA now "Buy Now — $29" → checkout.
- `src/components/sections/Hero.tsx`, `Nav.tsx`, `AntiElgato.tsx` — download buttons → DownloadGate.

## Known issues / blockers
- **hello@unshifty.com not routed.** hPanel → Emails → Forwarders → add hello@unshifty.com → personal inbox.
- **LemonSqueezy license keys not enabled.** Products → Unshifty → Settings → "Generate license keys" ON — must be done before any buyer can receive a key.
- **App changes not committed.** Trial/license code untested at release quality; should commit + cut v0.1.2 before promoting.
- **Activation limit handling weak.** HTTP 422 from LS (too many activations) surfaces as "key not found" — should be a distinct error message.
- **Announcements unpublished.** X thread and Reddit post drafted, not live.
