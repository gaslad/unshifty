# Unshifty — UI/UX Redesign Brief

> Self-contained brief for a UI AI agent. Paste this whole file as the prompt. Don't link out — everything needed to redesign is below.

---

## What you're designing for

Unshifty is a native macOS teleprompter for content creators. The pitch: "the teleprompter that fixes shifty eyes." Other teleprompters force a text box bigger than the camera lens, so the user's eyes visibly scan around the copy and viewers can tell they're reading. Unshifty shrinks the reading area down to a circle ("the Anchor") that fits behind the camera lens, so the user's gaze stays locked.

The product has been built — it works. Your job is to redesign the visual + interaction layer to look like a real product, not a prototype.

## Non-negotiables (do not redesign these out)

1. **The Anchor is a circle**, not a rectangle. Resizable on all sides. Text inside is always centered.
2. **The ring and orbital controls fade away** after ~1.5s of reading activity or pointer inactivity. Only centered text remains. This fade IS the product. Don't replace it with a panel that stays visible.
3. **A pull-handle on the ring lets the user drag-resize** the Anchor. Currently lives around 4-5 o'clock on the ring. Keep it intuitive — the user should never have to learn a keyboard shortcut to resize.
4. **Orbital controls** — round buttons arranged around the Anchor's perimeter. Each button = one control (lock, mirror, layers, help, speed, font size, undo, play, etc.). Don't move these into a sidebar or top bar. The orbit is part of the brand.
5. **Pure black background.** The reading area floats in black space. Negative space is the brand.
6. **Centered monospace text** for prompter content. Don't switch to a proportional or serif font.

## Brand foundations

- **Name.** Unshifty (capital U, no spaces).
- **Feature name.** "the Anchor" (the resizable circle).
- **Voice.** Direct, anti-establishment, creator-native. Short sentences. Verbs first. No marketing-speak.
- **Tagline.** "Stop looking like you're reading."

## Visual system

| Surface | Spec |
|---|---|
| Background | Pure black `#000000` to near-black `#0A0A0A`. No gradients except the ring glow. |
| Brand red (the ring) | Hot red with a soft outer glow. Range `#FF1F2D` – `#FF3344`. Lock the exact hex by sampling the existing app. |
| Prompter text | Warm off-white `#F0EDE6` (never pure white — pure white feels clinical, warm white reads like film). |
| UI labels | System font, white at 70-90% opacity. |
| Prompter font | Monospace, large, centered. SF Mono or equivalent. |
| Wordmark / marketing typography | Clean geometric sans (Inter, Söhne, similar). |
| Orbital control buttons | ~44px round, near-black fill, subtle red accent icon, no labels. |
| Ring stroke | ~3px, brand red, with soft outer glow (Gaussian blur, ~12px, ~40% opacity red). |
| Resize handle | Small filled red square or chevron at 4-5 o'clock on the ring. Always visible while pointer is active near the Anchor. |
| Fade timing | Ring + orbital buttons: 0% opacity after 1.5s read activity or pointer-still. Fade-in: instant on pointer movement near Anchor. Easing: ease-out, ~300ms. |

## What you can redesign freely

- Logo / wordmark (none currently — design one).
- App icon (current is generic — design a black squircle with a glowing red ring, no text).
- The shape and detail of orbital control button icons.
- Empty-state designs (no script loaded, etc.).
- Onboarding / first-run flow.
- Settings / preferences sheet.
- Script library / sidebar window.
- Marketing / landing page if asked.

## What to deliver

Unless otherwise specified, deliver in this order:

1. **App icon + wordmark.** Pure black, centered glowing red ring for the icon. Wordmark in clean geometric sans, must work at 16px and 256px.
2. **Main reading view.** The Anchor (ring + orbital controls + centered text), pre-fade and post-fade states. Show the transition.
3. **Resize interaction.** Pointer dragging the resize handle, with ring shrinking — show 3 sizes (large, medium, lens-sized).
4. **Empty state.** No script loaded. Anchor still visible, prompt to "Open a script" or "Paste text" centered inside.
5. **Settings sheet.** Should feel like a native Mac sheet, not a heavy modal.
6. **Marketing hero (optional).** The fade transition as a side-by-side: "before Unshifty" (visible eye-scanning, large rectangular teleprompter) vs. "after Unshifty" (locked gaze, tiny Anchor).

## Hard don'ts

- Don't add a top toolbar. The orbit is the toolbar.
- Don't add panels or sidebars to the main reading view. Black, ring, text. That's it.
- Don't gradient anything except the ring's outer glow.
- Don't use stock photos of YouTubers / podcasters anywhere.
- Don't draw a literal eye or a literal beamsplitter rig in the icon. Too on-the-nose.
- Don't use color other than red and warm-white. The whole palette is: black, red, off-white. That constraint IS the brand.
- Don't hide the resize handle. Discoverability is the whole UX challenge — if users don't know they can shrink the Anchor, the product fails.

## Reference: the canonical product paragraph

> Other teleprompters give you "shifty eyes" — the visible scanning that tells your audience you're reading. The pro fix is hardware: Elgato's $300 Prompter, where the reading area shrinks down to lens-size. Unshifty does that in software. Drag the Anchor — a resizable circle of text — down to the size of your camera lens, and the scanning disappears. The ring and controls fade away mid-read; only the words remain, floating where the lens is.

If a design decision conflicts with that paragraph, the paragraph wins.
