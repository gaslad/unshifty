---
version: alpha
name: Unshifty
description: >
  The visual system for Unshifty across macOS, iOS, web, and marketing.
  One palette, six brand colors, applied consistently everywhere: the
  prompter, the app shell, the website, slides, and brochures share the
  same token model. Toxic Orange is the default action color and Anchor
  ring; alternate presets remap `primary` to approved brand derivatives.
  Black Kite is the brand dark; Morning Snow is the brand light.
colors:
  # Brand neutrals
  ink: "#351E1C"           # Black Kite. Brand dark. Reading surface, marketing dark.
  ink-deep: "#1A0E0D"      # Derived deeper Black Kite for layering on dark surfaces.
  paper: "#F5F4ED"         # Morning Snow. Default light surface, warm white.
  paper-mist: "#ECECDC"    # Amazon Mist. Subdued surface (cards, sidebars).

  # Brand accents
  primary: "#FF6037"       # Toxic Orange. Primary action everywhere — including the Anchor ring.
  primary-hover: "#FF7A55" # Lifted Toxic Orange for hover.
  primary-pressed: "#E04A24" # Compressed Toxic Orange for pressed.
  primary-glow: "#FF603766" # Toxic Orange @ 40% — the Anchor's outer glow.

  # Secondary / accent
  secondary: "#A0C9CB"     # Aqua Mist. Cool counterweight, info, links on dark.
  secondary-deep: "#6FA0A2" # Aqua Mist deepened for hover/text on light.
  garnet: "#733635"        # Garnet. Heavy accent, destructive surfaces, marketing depth.

  # Text
  text-on-ink: "#F5F4ED"        # Morning Snow. Default text on ink.
  text-on-ink-muted: "#F5F4EDB3" # 70% opacity. Captions, meta on dark.
  text-on-paper: "#351E1C"      # Black Kite. Default text on paper/paper-mist.
  text-on-paper-muted: "#351E1C99" # 60%. Captions, meta on light.

  # Semantic
  success: "#4F8A6B"       # Sage. Saved, confirmed, online.
  warning: "#D49A2E"       # Amber. Trial-expiring, recoverable issues.
  error: "{colors.garnet}" # Garnet. Failures, destructive actions.
  info: "{colors.secondary}" # Aqua Mist. Tips, banners.

  # Borders / surfaces
  border-subtle: "#351E1C14"   # 8% ink on light surfaces.
  border-strong: "#351E1C33"   # 20% ink.
  border-on-dark: "#F5F4ED1F"  # 12% paper on dark.
  surface-overlay: "#351E1CCC" # 80% ink. Modal scrims on light.

typography:
  # Display & headings — geometric sans (Inter)
  display:
    fontFamily: "Inter, -apple-system, BlinkMacSystemFont, sans-serif"
    fontSize: "4rem"          # 64px
    fontWeight: 700
    lineHeight: 1.05
    letterSpacing: "-0.02em"
  h1:
    fontFamily: "Inter, -apple-system, BlinkMacSystemFont, sans-serif"
    fontSize: "2.5rem"        # 40px
    fontWeight: 700
    lineHeight: 1.1
    letterSpacing: "-0.015em"
  h2:
    fontFamily: "Inter, -apple-system, BlinkMacSystemFont, sans-serif"
    fontSize: "2rem"          # 32px
    fontWeight: 600
    lineHeight: 1.15
    letterSpacing: "-0.01em"
  h3:
    fontFamily: "Inter, -apple-system, BlinkMacSystemFont, sans-serif"
    fontSize: "1.5rem"        # 24px
    fontWeight: 600
    lineHeight: 1.25
  # Body — system stack on Apple, Inter on web
  body-lg:
    fontFamily: "-apple-system, BlinkMacSystemFont, Inter, sans-serif"
    fontSize: "1.125rem"      # 18px
    fontWeight: 400
    lineHeight: 1.5
  body:
    fontFamily: "-apple-system, BlinkMacSystemFont, Inter, sans-serif"
    fontSize: "1rem"          # 16px
    fontWeight: 400
    lineHeight: 1.5
  body-sm:
    fontFamily: "-apple-system, BlinkMacSystemFont, Inter, sans-serif"
    fontSize: "0.875rem"      # 14px
    fontWeight: 400
    lineHeight: 1.45
  caption:
    fontFamily: "-apple-system, BlinkMacSystemFont, Inter, sans-serif"
    fontSize: "0.75rem"       # 12px
    fontWeight: 500
    lineHeight: 1.4
    letterSpacing: "0.02em"
  # Prompter — monospace, sized to the Anchor diameter at runtime
  prompter:
    fontFamily: "SF Mono, ui-monospace, Menlo, Consolas, monospace"
    fontSize: "var(--prompter-size, 2.5rem)" # 40px default; runtime-scaled.
    fontWeight: 500
    lineHeight: 1.35
    letterSpacing: "-0.005em"
  # Wordmark
  wordmark:
    fontFamily: "Inter, -apple-system, BlinkMacSystemFont, sans-serif"
    fontWeight: 800
    letterSpacing: "-0.04em"

spacing:
  # 4-pt grid. Names match Tailwind for portability.
  px: 1px
  0.5: 2px
  1: 4px      # xxs
  2: 8px      # xs
  3: 12px     # sm
  4: 16px     # md  (default)
  6: 24px     # lg
  8: 32px     # xl
  12: 48px    # 2xl
  16: 64px    # 3xl
  24: 96px    # 4xl  (marketing hero gutters)

rounded:
  none: 0
  sm: 4px        # inputs, small chips
  md: 8px        # default — buttons, cards
  lg: 12px       # large cards, sheets
  xl: 16px       # macOS sheets
  2xl: 24px      # marketing/billboards
  full: 9999px   # orbital buttons, the Anchor

elevation:
  flat: "none"
  resting: "0 1px 2px #0A0A0A1A"
  hover: "0 4px 10px #0A0A0A26"
  floating: "0 12px 32px #0A0A0A33"
  glow-anchor: "0 0 24px {colors.primary-glow}" # Anchor ring glow. Reserved for the Anchor only.

motion:
  duration-instant: 80ms
  duration-fast: 160ms
  duration-base: 240ms
  duration-slow: 320ms
  duration-fade-out: 1500ms      # Anchor ring fade-out trigger window
  ease-standard: "cubic-bezier(0.2, 0, 0, 1)"
  ease-out: "cubic-bezier(0, 0, 0.2, 1)"
  ease-in: "cubic-bezier(0.4, 0, 1, 1)"

components:
  # ---- Surfaces ----
  surface-default:
    backgroundColor: "{colors.paper}"
    textColor: "{colors.text-on-paper}"

  surface-muted:
    backgroundColor: "{colors.paper-mist}"
    textColor: "{colors.text-on-paper}"

  surface-dark:
    backgroundColor: "{colors.ink}"
    textColor: "{colors.text-on-ink}"

  surface-dark-deep:
    backgroundColor: "{colors.ink-deep}"
    textColor: "{colors.text-on-ink}"

  # ---- Buttons ----
  button-primary:
    backgroundColor: "{colors.primary}"
    textColor: "{colors.paper}"
    typography: "{typography.body}"
    rounded: "{rounded.md}"
    padding: "10px 16px"
    height: 40px
  button-primary-hover:
    backgroundColor: "{colors.primary-hover}"
  button-primary-pressed:
    backgroundColor: "{colors.primary-pressed}"
  button-primary-disabled:
    backgroundColor: "{colors.primary}"
    textColor: "{colors.paper}"
    # consumer applies 40% opacity

  button-secondary:
    backgroundColor: "{colors.paper-mist}"
    textColor: "{colors.text-on-paper}"
    rounded: "{rounded.md}"
    padding: "10px 16px"
    height: 40px
  button-secondary-hover:
    backgroundColor: "{colors.paper}"

  button-ghost:
    backgroundColor: "transparent"
    textColor: "{colors.text-on-paper}"
    rounded: "{rounded.md}"
    padding: "10px 12px"
    height: 36px
  button-ghost-on-dark:
    backgroundColor: "transparent"
    textColor: "{colors.text-on-ink}"

  button-destructive:
    backgroundColor: "{colors.garnet}"
    textColor: "{colors.paper}"
    rounded: "{rounded.md}"
    padding: "10px 16px"

  # ---- Inputs ----
  input:
    backgroundColor: "{colors.paper}"
    textColor: "{colors.text-on-paper}"
    rounded: "{rounded.sm}"
    padding: "8px 12px"
    height: 36px
  input-focus:
    backgroundColor: "{colors.paper}"
    # consumer applies 2px ring in {colors.primary} at 50% opacity

  # ---- Card ----
  card:
    backgroundColor: "{colors.paper}"
    textColor: "{colors.text-on-paper}"
    rounded: "{rounded.lg}"
    padding: 24px

  # ---- Anchor (signature) ----
  anchor-ring:
    backgroundColor: "transparent"
    textColor: "{colors.text-on-ink}"
    # 3px stroke in {colors.primary}, glow {elevation.glow-anchor}
    rounded: "{rounded.full}"

  orbital-button:
    backgroundColor: "{colors.ink-deep}"
    textColor: "{colors.primary}"
    rounded: "{rounded.full}"
    size: 44px
  orbital-button-hover:
    backgroundColor: "{colors.ink}"

  # ---- Sheets / Modals ----
  sheet:
    backgroundColor: "{colors.paper}"
    textColor: "{colors.text-on-paper}"
    rounded: "{rounded.xl}"
    padding: 24px
---

## How to use this file

This file is the single source of truth for Unshifty's visual identity across
macOS, iOS (future), web, and marketing. It is written to be consumed by both
humans and coding agents.

- **Tokens (YAML front matter)** are normative. Code should read these
  values, not duplicate them at call sites. `ThemePresets.swift` is the one
  hand-mirrored Swift token-definition file and must stay in parity with
  `brand/themes/*.yaml` via `ThemeTests`.
- **Prose (markdown body)** explains *why* and *where*. Token references
  appear inline as `{colors.primary}` so they can be resolved mechanically.
- **Section order** follows the DESIGN.md spec: Overview, Colors,
  Typography, Layout, Elevation & Depth, Shapes, Components, then
  platform/motion/dos guidance.

If you're a coding agent applying this file: see *Migration map* at the
bottom for the explicit mapping from historical hex values in source to token
names. Do not introduce new call-site hex values — extend the token set first,
then reference it.

## Overview

Unshifty is a native macOS teleprompter. The product visual is the **fade**: the
Anchor ring and orbital controls dissolve mid-read until only centered text
remains floating in dark space. Every surface — in-app, web, slide, brochure —
earns its right to exist by either showing that fade or getting out of its way.

**One token model, applied everywhere.** The same six brand colors run from the
prompter to the brochure. The default prompter view leans on the dark side of
the palette (`ink` + Toxic Orange `primary` + `text-on-ink`); alternate presets
remap `primary` to approved brand derivatives while keeping the same roles.
Marketing leans on the light side (`paper` + default `primary` +
`text-on-paper`). They are the same system, lit differently — never two systems
trying to look alike.

This is the single source of truth. If a marketing page, App Store listing,
slide deck, in-app label, or icon disagrees with this file, this file wins.

### Principles

- **Negative space is the brand.** Every surface holds large empty regions.
  Density is a failure mode.
- **One action per view.** Toxic Orange is loud on purpose. If two CTAs fight
  on the same screen, one is wrong.
- **Mono for the read, sans for everything else.** Prompter content is always
  monospace, centered, large. UI labels are system/Inter.
- **Motion is the product.** The 1.5s Anchor fade is a brand asset; respect
  its timing. Outside the Anchor, motion is restrained — 160–240ms,
  ease-standard.
- **Hierarchy by space, not by weight.** Prefer larger gaps over heavier
  weights. We have one bold accent (Toxic Orange); we don't need a second.
- **Honest over magical.** No skeuomorphism, no gradients except the Anchor's
  outer glow. Flat, sharp, Mac-native.

## Colors

The palette has six brand colors and a small derived set for semantics. Every
color in the system is a token reference at call sites; raw hex values belong
only in token definition surfaces (`DESIGN.md`, `brand/themes/*.yaml`, and
`ThemePresets.swift`).

### Brand neutrals

| Token | Hex | Where it lives |
|---|---|---|
| `ink` (Black Kite) | `#351E1C` | Brand dark. Prompter background, marketing dark backdrops, dark UI surfaces. |
| `ink-deep` | `#1A0E0D` | Derived deeper Black Kite. Layering on dark — orbital fills, dropdowns over `ink`. |
| `paper` (Morning Snow) | `#F5F4ED` | Default light surface — settings, library, web body, brochure paper. |
| `paper-mist` (Amazon Mist) | `#ECECDC` | Subdued surface — cards, sidebars, alternating rows. |

### Brand accents

| Token | Hex | Where it lives |
|---|---|---|
| `primary` (Toxic Orange default) | `#FF6037` | The default brand action color. Primary CTAs, links, the default Anchor ring, the resize handle, the icon's glow. Theme presets may remap `primary` to approved brand derivatives. |
| `secondary` (Aqua Mist) | `#A0C9CB` | Cool counterweight. Info pills, secondary marketing accents, text links on dark when the orange would be too loud. |
| `garnet` | `#733635` | Destructive actions, error surfaces, deep marketing accents (competitor comparison, footer). |

### Semantic

| Token | Resolves to | Use |
|---|---|---|
| `success` | `#4F8A6B` (sage) | Saved, connected, trial active. |
| `warning` | `#D49A2E` (amber) | Trial expiring, recoverable issues, microphone off. |
| `error` | `garnet` | Failed save, lost connection, destructive confirmations. |
| `info` | `secondary` | Tips, neutral banners, "what's new" callouts. |

### Pairings (verified contrast)

| Foreground | Background | Ratio | Pass |
|---|---|---|---|
| `text-on-ink` (#F5F4ED) | `ink` (#351E1C) | 15.5:1 | AAA |
| `text-on-ink` | `ink-deep` (#1A0E0D) | 18.4:1 | AAA |
| `text-on-paper` (#351E1C) | `paper` (#F5F4ED) | 15.5:1 | AAA |
| `text-on-paper` | `paper-mist` (#ECECDC) | 14.6:1 | AAA |
| `paper` | `primary` (#FF6037) | 3.0:1 | AA Large (≥18pt or ≥14pt bold) + UI components |
| `ink` | `primary` (#FF6037) | 5.2:1 | AA all text sizes |
| `text-on-ink` | `garnet` (#733635) | 7.5:1 | AAA |
| `secondary` (#A0C9CB) | `ink` (#351E1C) | 8.0:1 | AAA |

**Rule:** Toxic Orange on `paper` passes for **large text and UI components
only** — never for body copy. Body text on a Toxic Orange button must be
`ink`, not `paper`. Body text on a `paper` background that needs the brand
accent should use `garnet` or `ink`, not `primary`.

## Typography

**Two families, one fallback chain.**

- **Inter** — display, headings, wordmark, marketing. Fallback: `-apple-system`.
- **System (SF Pro on Apple)** — UI labels, body. Inter is the web fallback.
- **SF Mono** — prompter content only.

Don't introduce a third family. Don't use a serif anywhere. Don't switch
prompter to a proportional font.

### Scale

| Token | Size | Use |
|---|---|---|
| `display` | 64 / 1.05 / -0.02em | Marketing hero, slide titles. |
| `h1` | 40 / 1.1 / -0.015em | Page headers (settings, library, web). |
| `h2` | 32 / 1.15 / -0.01em | Section headers. |
| `h3` | 24 / 1.25 | Card titles, sub-sections. |
| `body-lg` | 18 / 1.5 | Marketing body, long-form. |
| `body` | 16 / 1.5 | App body, default. |
| `body-sm` | 14 / 1.45 | Dense UI, table rows. |
| `caption` | 12 / 1.4 / +0.02em | Meta, timestamps, labels (often uppercase). |
| `prompter` | runtime-scaled / 1.35 | The read. Centered. Monospace. |

### Wordmark

"Unshifty" set in **Inter ExtraBold (800)**, letter-spacing `-0.04em`. The cap
"U" can carry a subtle filled circle inside the bowl — never a literal eye.
Wordmark must remain legible at 16px (favicon, menu-bar) and at 256px (icon
file, hero). Do not pair the wordmark with a separate symbol mark — the icon
(black squircle, glowing ring) carries the symbol weight on its own.

### Prompter

The prompter is the single piece of typography that must scale fluidly. Its
size is bound to the Anchor diameter at runtime; smaller Anchor = smaller text,
maintained at the same line-height and weight. The prompter never changes
font, color, or alignment between sizes. It is always:

- SF Mono (or platform monospace fallback)
- 500 weight
- Centered
- `text-on-ink`

## Layout

**4-pt grid.** All spacing tokens are multiples of 4. Most layouts use 8-pt
multiples (`2`, `4`, `6`, `8`); 4 (`1`) is for fine-grained adjustments.

### Containers

| Surface | Max width | Default gutters |
|---|---|---|
| App settings sheet | 560 | 24 |
| App library window | 880 | 16 |
| Web body | 1120 | 24 mobile / 48 desktop |
| Marketing hero | 1280 | 24 mobile / 96 desktop |
| Slide (16:9) | 1920×1080 | 96 outer / 48 inner |

### Grid

- **Web/marketing:** 12 columns, 24px gutters, 16px outer padding under 768px,
  48px outer padding above.
- **App (macOS):** no grid system. Use stack layouts (HStack/VStack) with
  spacing tokens.
- **iOS (future):** 4-pt grid, safe-area insets respected on every screen,
  44pt minimum touch target.

### Density

The app runs at one density. The prompter is the only element that scales
fluidly. Don't ship a "compact" mode — clarity beats efficiency here.

## Elevation & Depth

We use almost no shadows. Depth comes from color, spacing, and (on the Reading
Surface only) the ring glow.

| Token | Use |
|---|---|
| `flat` | Default. App body, prompter, most marketing. |
| `resting` | Inputs, list rows on hover. |
| `hover` | Cards, buttons on hover (light surfaces only). |
| `floating` | Sheets, dropdowns, popovers. |
| `glow-anchor` | The Anchor ring. Don't use anywhere else. |

The Anchor's glow is a **product feature, not a UI effect.** Don't reuse it
on buttons, cards, or marketing — it loses meaning if it's everywhere.

## Shapes

| Token | Use |
|---|---|
| `none` | The prompter, the Anchor's interior. |
| `sm` (4px) | Inputs, chips, dense UI. |
| `md` (8px) | Default for buttons, cards, modals. |
| `lg` (12px) | Library cards, marketing cards. |
| `xl` (16px) | macOS sheets, large modals. |
| `2xl` (24px) | Marketing billboards, slide containers. |
| `full` | Orbital buttons, the Anchor ring, avatars. |

**Rule:** The Anchor is a perfect circle. Never an oval, never a rounded
rectangle. Resizing scales width and height in lockstep.

## Components

### Buttons

Primary, secondary, ghost, destructive. All 40px tall (36px for ghost),
rounded-md, body-sized text. Buttons never carry icons inside the prompter
view — the orbital buttons are the prompter's only controls.

| State | Primary | Secondary | Ghost | Destructive |
|---|---|---|---|---|
| Default | `primary` fill | `paper-mist` fill | transparent | `garnet` fill |
| Hover | `primary-hover` | `paper` fill | `paper-mist` fill | `garnet` lifted 8% |
| Pressed | `primary-pressed` | `paper-mist` darker | `paper-mist` | `garnet` compressed 8% |
| Focus | 2px `primary` ring @ 50% | same ring | same ring | same ring |
| Disabled | base @ 40% opacity | base @ 40% | base @ 40% | base @ 40% |

### Inputs

Single-line text, multi-line text, search. All on `paper`, `sm` rounded, 36px
height (single-line). Focus ring is the same 2px `primary` @ 50% used on
buttons — it's the system-wide focus signature.

Multi-line script editors (the only place we use a real `<textarea>`) get
24px padding and respect prompter typography rules: monospace, large,
centered. Yes, that includes the script editor — the user is *previewing the
read* while they type.

### Cards

`paper` background, `lg` rounded, 24px padding, no shadow by default.
Hovering a clickable card lifts to `hover` shadow with a 160ms ease-standard
transition. Cards on `paper-mist` swap their background to `paper` for
contrast.

### Navigation

- **macOS:** native menu bar. Don't build a custom top toolbar in the app
  shell. The orbit IS the toolbar in the prompter view; everywhere else
  uses standard NSToolbar / SwiftUI `.toolbar`.
- **Web:** simple top bar — wordmark left, three links right (Features,
  Pricing, Buy). No mega-menu. No sticky banner.
- **iOS (future):** native nav bar with large titles, tab bar at the bottom
  for top-level destinations.

### Modals & sheets

macOS sheets, not floating modals. `xl` rounded, 24px padding, 480–560px wide
unless content demands more. Single primary action bottom-right, secondary
("Cancel") to its left, tertiary ghost ("Learn more") far left.

Settings use the native macOS Settings scene with top toolbar tabs, not a
custom sidebar or in-content tab strip. Current tabs are **Appearance**,
**Reading**, **Anchor**, **Controls**, and **Remote**.

### The Anchor (signature)

- 3px stroke in `primary` (Toxic Orange).
- `glow-anchor` outer glow (Gaussian blur ~12px, `primary-glow`).
- Resize handle at 4–5 o'clock: 8px filled square in `primary`, always
  visible while pointer is active near the Anchor.
- Centered text inside, prompter typography, in `text-on-ink`.
- Sits on `ink` (Black Kite) — never on pure black, never on a colored
  background.
- Fades to 0% opacity after 1500ms of read activity or pointer-still. Fade-in
  is instant on pointer movement near the Anchor. Easing: `ease-out`, 320ms.

### Orbital buttons (signature)

- 44px circular, `ink-deep` fill, `primary` icon (full saturation — the icon
  is the only color cue inside the button).
- Arranged radially around the Anchor's perimeter at fixed angular slots.
- Same fade behavior as the ring.
- Never carry text labels — discoverability comes from icon clarity and
  first-run onboarding, not from labels.

## Platform considerations

### macOS

- Use SwiftUI / AppKit native controls wherever possible. Don't reimplement
  what `NSButton` / `Button` already does.
- Window chrome: standard traffic-light buttons, unified title-bar where it
  fits. The prompter view uses a borderless, transparent-background window;
  everything else is a normal titled window.
- Menu bar: full menu (`Unshifty`, `File`, `Edit`, `View`, `Anchor`,
  `Window`, `Help`). Keyboard shortcuts for every orbital control.
- Light/Dark mode: the prompter view ignores system appearance — it's always
  on `ink`. Settings, library, and sheets follow the system appearance, using
  `paper` for light and `ink` for dark.

### iOS (future)

- 44pt minimum touch target. Orbital buttons stay 44pt — they already meet
  the bar.
- Respect safe areas; the prompter view treats the safe-area top inset as
  the top of the canvas (the Anchor centers in the available rect, not the
  raw screen).
- No hover state — `button-*-hover` tokens collapse to default. Pressed state
  is the only feedback.
- Long-press replaces right-click for orbital secondary actions.

### Web

- Mobile-first. Hero copy and CTA must hold on a 360-wide viewport without
  scaling.
- Breakpoints: `sm 640`, `md 768`, `lg 1024`, `xl 1280`, `2xl 1536`. Use
  Tailwind's defaults. Don't invent custom breakpoints.
- The marketing hero is the fade transition shown as video or scroll-driven
  animation: ring + orbital buttons fade out, only centered text remains.
  Don't ship a static hero.
- Web fonts: load Inter via `font-display: swap`. SF Mono falls back to
  `ui-monospace`; do not ship a webfont monospace.

### Marketing & print

- Slide decks: `ink` background, Inter Bold display, `primary` for the one
  fact per slide that matters. `secondary` (Aqua Mist) for secondary
  callouts. Slides are 16:9, 1920×1080.
- Brochures and one-pagers: `paper` background, `text-on-paper` body,
  `primary` for CTAs, `garnet` for emphasis blocks. Match the web type
  scale (display/h1/body-lg).
- The Anchor visual must appear at least once per surface — print the fade
  as a small inline figure.
- Never paste raw screenshots of the app's full UI without the fade. The
  product is the fade.

## Motion & interaction

| Use | Duration | Easing |
|---|---|---|
| Button hover/pressed | 80–160ms | `ease-standard` |
| Sheet open / dismiss | 240ms | `ease-out` / `ease-in` |
| Card lift on hover | 160ms | `ease-standard` |
| Page transition (web) | 240ms | `ease-out` |
| Anchor ring fade-out | 320ms after 1500ms hold | `ease-out` |
| Anchor ring fade-in | instant | — |
| Orbital reveal on pointer | 160ms | `ease-out` |
| Prompter scroll | matches user scroll velocity | linear |

**When to animate.** Animate state changes (open, close, hover, focus,
fade). Don't animate decorative motion — no parallax, no Lottie loaders, no
hovering particles. The fade is the only ambient motion the brand owns.

**Reduced motion.** Respect `prefers-reduced-motion`. The Anchor fade still
happens (it's product behavior, not decoration), but page-transition and
hover micro-animations collapse to instant.

## Do's and Don'ts

**Do**

- Treat the prompter view as sacred: `ink` + `primary` ring + monospace
  centered text + the fade.
- Use Toxic Orange exactly once per view, on the action that matters.
- Hold large empty regions on every surface. Negative space is the brand.
- Use the system's tokens — never hardcode hex values in code.
- Verify text contrast against the pairings table before shipping a new
  color combination.

**Don't**

- Don't put two `primary` actions on the same surface.
- Don't reuse `glow-anchor` outside the Anchor — the glow is product, not
  decoration.
- Don't add a third typeface, a serif, or a script font.
- Don't gradient anything except the Anchor's outer glow.
- Don't show the full app UI in marketing without showing the fade.
- Don't add a sidebar, top toolbar, or panel to the prompter view.
- Don't introduce shadows on the prompter view — only the Anchor glows.
- Don't use stock photos of creators. Use the product itself.
- Don't draw a literal eye, lens, or beamsplitter. Too on-the-nose.

## Theme presets

Twelve locked presets ship in the macOS app. Picker lives in **Settings →
Appearance** (`Cmd+,`); selection persists across launches. **`toxic_dark` is the
default** — marketing and App Store screenshots stay on it.

Spec for the layer:

- A **preset** redefines `ink`, `ink-deep`, `paper`, `paper-mist`,
  `primary`, `primary-hover`, `primary-pressed`, `primary-glow`,
  `secondary`, and `garnet`. All other tokens (text-on-*, semantic, borders)
  are derived by the same rules everywhere — never hand-authored per preset.
- Typography, spacing, rounded, motion, and elevation are **theme-invariant**
  — presets touch color only.
- The Anchor's behavior is theme-invariant: it always uses `primary` for the
  ring and `glow-anchor` for the glow.
- Each preset declares a **`prompter:` block** naming which token resolves
  to the prompter's background and text. Most presets keep the prompter on
  `ink`. `toxic_light`, `vapor_light`, and `mono_light` opt for a paper
  background with ink or primary text. `cherry_cola`, `cosmos_marble`, and
  `candy_blush` preserve their reference color relationships where they remain
  readable; see below.
- Presets ship as YAML fragments under `brand/themes/<name>.yaml`. Swift
  literals in `ThemePresets.swift` mirror them; round-trip tests in
  `ThemeTests.swift` enforce parity. `prompter.background` accepts `ink`,
  `paper`, or `primary`; `prompter.text` accepts `text-on-ink`,
  `text-on-paper`, or `primary`.

### Locked palettes

Theme presets may remap the authored color tokens to create distinct visual
moods, but each preset still uses the same token roles. `toxic_dark` is the
brand-default palette: Black Kite (`#351E1C`) as `ink`, Toxic Orange
(`#FF6037`) as `primary` and Anchor ring, with Morning Snow (`#F5F4ED`) as the
prompter text — same tokens the marketing site uses. `toxic_light` uses the Cream Vanilla reference palette: cream `#EFE6DE`
as the prompter background with dark red `#8E1B12` text. `cobalt_dark` displays
as **Tokyo Night** and uses the Void reference palette: near-black `#100101` as
the prompter background with red `#FF0033` text.
`forest_dark` now uses the Forest Night / Coral Red reference palette: deep
green `#013220` as `ink` with Coral Red `#FF5E5B` as the prompter text.
`vapor_light` uses the Ghost White reference palette: Ghost White `#F7F7FF` as
the prompter background with deep blue `#29207F` text. `mono_light` now displays
as **Berry Light** and uses the Berry reference palette: Berry `#E7B7C2` as the
prompter background with near-black `#120D10` text. `cherry_cola` uses Cherry
Cola red `#9A0002` as the prompter background with cream `#EEE6DF` text.
`cosmos_marble` uses Cosmos Marble blue `#74A5BE` as the prompter background
with dark red `#631716` text. `candy_blush` uses Candy Blush cream `#FFE7C0`
as the primary/ring/text color on the image's pink `#ED7ABD` background.
`boring_black`, `boring_grey`, and `boring_white` are intentionally neutral:
monochrome palettes with restrained gray accents and practical readability.

| Preset | mood | primary | secondary | prompter background | prompter text |
|---|---|---|---|---|---|
| `toxic_dark` (default) | dark | `#FF6037` Toxic Orange | `#A0C9CB` Aqua Mist | `ink` (`#351E1C`) Black Kite | **`text-on-ink`** (#F5F4ED Morning Snow, AAA 12.51:1) |
| `toxic_light` | light | `#8E1B12` dark red | `#C77B70` muted red | **`paper`** (#EFE6DE) | **`primary`** (#8E1B12, AAA 7.36:1) |
| `forest_dark` | dark | `#FF5E5B` Coral Red | `#FF8A84` coral mist | `ink` (`#013220`) | **`primary`** (#FF5E5B, AA 4.74:1) |
| `cobalt_dark` / Tokyo Night | dark | `#FF0033` Void red | `#FF4C63` red mist | **`ink`** (#100101) | **`primary`** (#FF0033, AA 5.16:1) |
| `vapor_light` | light | `#918CF6` ghost blue | `#A4A0F5` blue mist | **`paper`** (#F7F7FF) | **`text-on-paper`** (#29207F, AAA 12.26:1) |
| `mono_light` / Berry Light | light | `#B9667F` berry accent | `#D78CA0` berry mist | **`paper`** (#E7B7C2) | **`text-on-paper`** (#120D10, AAA 10.96:1) |
| `cherry_cola` / Cherry Cola | dark | `#EEE6DF` cream | `#F5C4BC` cola cream | **`ink`** (#9A0002) | **`primary`** (#EEE6DF, AAA 7.17:1) |
| `cosmos_marble` / Cosmos Marble | light | `#74A5BE` blue | `#A8C9D8` blue mist | **`primary`** (#74A5BE) | **`text-on-paper`** (#631716, AA 4.73:1) |
| `candy_blush` / Candy Blush | light | `#FFE7C0` candy cream | `#F2A4CC` blush pink | **`paper`** (#ED7ABD) | **`primary`** (#FFE7C0, visual match 2.15:1) |
| `boring_black` / Boring Black | dark | `#808080` neutral gray | `#B3B3B3` soft gray | **`ink`** (#0A0A0A) | **`text-on-ink`** (#F2F2F2, AAA 17.68:1) |
| `boring_grey` / Boring Grey | light | `#7C7C7C` mid gray | `#A0A0A0` soft steel | **`paper`** (#DDDDDD) | **`text-on-paper`** (#111111, AAA 13.90:1) |
| `boring_white` / Boring White | light | `#808080` neutral gray | `#A6A6A6` cool gray | **`paper`** (#FFFFFF) | **`text-on-paper`** (#111111, AAA 18.88:1) |

Derived per-preset (computed, not authored): `ink-deep` is a deeper form of
`ink`; `paper-mist` is a muted form of `paper`; `primary-hover` is a lifted
`primary`; `primary-pressed` is a compressed `primary`; `primary-glow` =
`primary` @ 40% opacity (hex suffix `66`).

**Reference prompter surfaces**: `toxic_dark` renders Morning Snow text
(`#F5F4ED`) on Black Kite (`#351E1C`) — WCAG AAA at 12.51:1. `toxic_light`
renders dark red text (`#8E1B12`) on Cream Vanilla (`#EFE6DE`) — WCAG AAA at
7.36:1. `forest_dark` renders Coral Red (`#FF5E5B`) on Forest Night green
(`#013220`) — WCAG AA at 4.74:1. Tokyo Night renders red text (`#FF0033`) on
Void black (`#100101`) — WCAG AA at 5.16:1. `vapor_light`
renders deep blue (`#29207F`) on Ghost White (`#F7F7FF`) — WCAG AAA at 12.26:1.
Berry Light renders near-black (`#120D10`) on Berry (`#E7B7C2`) — WCAG AAA at
10.96:1. Cherry Cola renders cream (`#EEE6DF`) on Cherry Cola red (`#9A0002`)
— WCAG AAA at 7.17:1. Cosmos Marble renders dark red (`#631716`) on blue
(`#74A5BE`) — WCAG AA at 4.73:1. Candy Blush renders cream (`#FFE7C0`) on
pink (`#ED7ABD`) — 2.15:1. That pair is an intentional visual-reference match
and does not clear WCAG AA for text. The dark reference pairings deliberately
fall short of AAA (7:1) to preserve the reference images' color relationships.
`ThemeTests.swift` applies scoped relaxed floors for those reference pairings
only; all other prompter surfaces hold ≥7:1. The three boring presets are
explicitly tuned to clear the default floors without additional exceptions.

### Contrast (verified for every preset)

`ThemeTests.swift` asserts the pairings table holds for all twelve presets.
Floors: `text-on-ink vs ink ≥ 7`, `text-on-paper vs paper ≥ 7`,
`ink vs primary ≥ 4.5`, `paper vs primary ≥ 2.7` (UI-component context only,
relaxed for reference-derived Forest Dark, Berry Light, Cherry Cola, Cosmos
Marble, and Candy Blush accents),
`text-on-ink vs garnet ≥ 4.5`, `secondary vs ink ≥ 4.5`,
`promptText vs promptBackground ≥ 4.5` for AA reference pairings / ≥ 7 for all
others, except Candy Blush's explicit pink/yellow visual-match pairing at
≥2.0.
Marketing is unaffected — only the app shell re-skins.

### Switch behavior

Picking a preset in Preferences immediately resets `appearance.backgroundColor`
and `appearance.textColor` to the new theme's prompter surface — a deliberate
"fresh start." After the switch, the per-anchor color picker
(`AnchorContextMenu`) still lets the user override locally; that override
persists until the next theme switch.

## Migration map (resolved)

The original migration is done — every call site below now reads from the
active `Theme` (via `@Environment(\.theme)`). Hex literals appear only in
`ThemePresets.swift` (token *definitions*, not call sites).

| File | Was | Now |
|---|---|---|
| `Appearance.swift:18` | `Color(red: 0.012, green: 0.014, blue: 0.018)` (≈ `#030405`) | `Theme.default.promptBackground` (active theme's `ink` for default-presets, `paper` for `vapor_light`/`mono_light`) |
| `Appearance.swift:20` | `Color.white` | `Theme.default.promptText` |
| `TeleprompterViewport.swift:51` (Anchor ring stroke) | `.stroke(.red, lineWidth: 6)` | `.stroke(theme.primary, lineWidth: 6)` |
| `TeleprompterViewport.swift:52` (Anchor ring shadow) | `.shadow(color: .red.opacity(0.70), …)` | `.shadow(color: theme.primaryGlow, …)` |
| `TeleprompterViewport.swift:265, 270, 273` (resize handle) | `.red` stroke / icon / shadow | `theme.primary` / `theme.primary` / `theme.primaryGlow` |
| `ContentView.swift:260` (bottom progress bar stroke) | `.stroke(.red, …)` | `.stroke(theme.primary, …)` |
| `ContentView.swift:261` (bottom progress bar shadow) | `.shadow(color: .red.opacity(0.70), …)` | `.shadow(color: theme.primaryGlow, …)` |
| `AnchorContextMenu.swift:149-168` (per-anchor picker palette) | hardcoded `Color(red: …)` palette | **left untouched** — these are per-anchor user *overrides*, not theme tokens. |

**Note:** the original Migration map cited `ContentView.swift:260-261` as the
"Anchor ring." Those lines are actually the bottom progress bar — the real
Anchor ring stroke is in `TeleprompterViewport.swift:51-52`. Both migrated to
`theme.primary` / `theme.primaryGlow`.

### Known follow-ups (not in current migration scope)

These are red/black/white literals that would benefit from theme tokens but
fell outside the original Migration map. Surface as a separate cleanup pass:

- `ScriptListRow.swift:73` — `.red` delete icon → `theme.garnet`.
- `FirstRunCoachmarks.swift:45` — `Color.black.opacity(0.55)` overlay →
  `theme.surfaceOverlay` (which is `ink @ 80%`).
- `KeycapButton.swift` — `Color.black` / `Color.white` for grain/sheen
  effects. These are visual-chrome effects, not brand colors; leave for now.

### Swift surface (shipped)

```swift
@Environment(\.theme) private var theme        // value-type read path
@EnvironmentObject private var themeManager: ThemeManager  // write path

theme.ink, theme.primary, theme.primaryGlow, theme.garnet, …
themeManager.preset = .vaporLight              // triggers re-skin + persist
```

`Theme` is a value type with the brand tokens plus the prompter mapping;
derived tokens (`textOnInk`, `borderSubtle`, etc.) are computed properties.
`ThemeManager` is an `@ObservableObject` that loads/saves via the existing
`Persistence` pattern using key `"appearance.themePreset"`.

## Open items

Placeholders pending the canonical source. Update this file when each is
locked.

- Wordmark file (Inter ExtraBold is the spec; the actual `.svg` doesn't
  exist yet).
- App icon — `ink-deep` squircle, centered Anchor ring in `primary` with
  `glow-anchor` outer glow, no text.
- Favicon at 16px, 32px, 180px (apple-touch-icon).
- Demo video of the Anchor fade on a real recording rig.
