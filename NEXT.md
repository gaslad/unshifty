# Next — Unshifty

**Wire payment checkout so the site can actually take money.**

**Intelligence:** Medium
**Effort:** Medium
**Best-fit agent:** Claude Code — needs to evaluate Lemonsqueezy vs. alternatives for a direct-download Mac app trial-first flow, then implement the right one across site + app.

## Why
The site sells a $29 one-time license with an optional $5/mo AI add-on, but there is no checkout link anywhere. Until payment is wired, the trial ends and the user has nowhere to go. Lemonsqueezy is the pre-decided processor (project memory, not Stripe) but the user wants a quick sanity check before committing to the integration.

## How to start
1. Read `unshifty-site/src/components/sections/Pricing.tsx` and `unshifty-site/src/lib/constants.ts` to see what's already referenced.
2. Evaluate Lemonsqueezy vs. Paddle vs. Polar.sh on: merchant-of-record (tax handling), direct-download DMG support, one-time + subscription in same checkout, macOS trial unlock flow.
3. If Lemonsqueezy is confirmed: create product + variant in LS dashboard, get checkout URL, wire it into the site's pricing CTA buttons.
4. If a better option surfaces: present the tradeoff to the user before touching code.

## Done when
- A real checkout URL exists for the $29 one-time license.
- Clicking "Buy" on unshifty.com opens a working payment page.
- The in-app trial-end prompt has a destination to send the user to.

## Pending (human, independent)
- Fix `hello@unshifty.com`: hPanel → Emails → Forwarders → add forwarder → send test email.
- Post X thread: x.com → compose → Drafts → "Every teleprompter puts the text..." → Post all.
- Post Reddit: reddit.com/r/NewTubers → paste title + body below.

## Reddit r/NewTubers post (paste-ready)

**Title:**
```
I kept looking "shifty" no matter which teleprompter I used. Built a fix.
```

**Body:**
```
Every teleprompter I tried put the text in the same wrong place: the corner, the notch, or a strip down the side. My eyes would drift there. Viewers called it out immediately — "you look like you're reading," "shifty eyes," "you never look at me."

The problem isn't confidence. It's geometry.

Your eyes land where the text is. If the text isn't behind the lens, your gaze isn't at the lens.

I built Unshifty for Mac to fix this. The core feature is called The Anchor — a circular, draggable, resizable reading window. You drag it until it's sitting right behind your camera lens. Shrink it until it matches the lens diameter. Now you're looking at the words *and* the lens at the same time.

That's it. That's the whole insight.

It also has:
- On-device script cleanup (strips markdown, timestamps, removes filler — so you read what you mean to say)
- Optional AI rewrite to convert written prose into spoken rhythm (bring your own API key)
- Global hotkeys + game controller support so you never have to touch the Mac mid-take
- 12 themes, OpenDyslexic font option, mirror flip for beamsplitter rigs

$29 one-time. 3-day free trial, no card, clock starts on your first actual read session (not on launch).

→ https://unshifty.com

Happy to answer questions about how the Anchor works or why I went with a circular reading area instead of a strip.
```
