# Learnings — Unshifty

Durable findings worth remembering across sessions. New entries on top.

---

## 2026-05-17 — Keep app-state reset tooling global when the mechanism is just `defaults`

Unshifty's trial/license debugging needed a repeatable way to inspect and reset
`license.trialStartDate` and `license.key`, but the actual mechanism is not
Unshifty-specific — it is generic macOS `UserDefaults` editing by bundle id.
The durable pattern is to keep that helper in `_tools` as
`/Users/gaston/Projects/_tools/bin/app-license-state`, then point the app repo
docs at the stable global path. That keeps repo-specific docs focused on key
names and behavior while the underlying reset CLI stays reusable.

**Rule:** if the debugging surface is "edit a few defaults keys, relaunch the
app, verify behavior," promote the command into `_tools/bin` unless it depends
on repo-local code or secrets.

## 2026-05-17 — Keep HTTP mismatch probes global when the problem is shell-vs-browser visibility

The Hostinger DMG debugging path needed repeated checks of status codes,
headers, response bodies, and challenge-page fingerprints, but none of that is
specific to Unshifty. The durable pattern is to keep the probe in `_tools` as
`/Users/gaston/Projects/_tools/bin/http-surface-check`, then let each repo
document its own important URLs and interpretation rules.

**Rule:** if the debugging task is "what does this URL return to curl, and does
it smell like an edge/browser challenge page?", promote the probe into
`_tools/bin` unless it depends on app-specific auth or deploy logic.

## 2026-05-17 — Keep SSH tuple and banner diagnostics global when the failure is below deploy logic

The Hostinger failure pattern here was often below the repo itself: is the
1Password agent socket present, are identities visible, does TCP connect, and
does an SSH banner ever arrive? That classification is reusable across projects,
so the durable pattern is to keep the probe in `_tools` as
`/Users/gaston/Projects/_tools/bin/hostinger-ssh-check`, then let each repo
document its own tuple and what to do with the result.

**Rule:** if the debugging task is "is this SSH failure agent, TCP, or
banner-timeout?", promote the probe into `_tools/bin` unless it depends on a
repo-local deploy script.

## 2026-05-17 — Keep installed-app identity checks global when the question is bundle metadata plus build stamp

The recurring macOS question was not just "did the build succeed?" but "which
installed app bundle am I actually looking at, and does it carry the expected
build stamp?" That pattern generalizes across apps, so the durable helper lives
in `_tools` as `/Users/gaston/Projects/_tools/bin/app-build-identity-check`.

**Rule:** if the debugging task is "what bundle id/version/executable/build
stamp is inside this installed app?", promote the checker into `_tools/bin`
unless it depends on repo-local packaging conventions only.

## 2026-05-14 — LemonSqueezy v1 API: products are dashboard-only; variants give the checkout URL

`POST /v1/products` returns HTTP 405. Products and variants can only be created via the LemonSqueezy dashboard — the v1 API is read-only for products. Once a product is published, the checkout URL lives in the product's `buy_now_url` attribute, fetchable via `GET /v1/products?filter[store_id]=<id>`. The URL format is `https://<store-slug>.lemonsqueezy.com/checkout/buy/<variant-uuid>`. License key generation is a per-product toggle in the dashboard — it must be ON or buyers won't receive a key in their receipt email. Minimum viable integration: (1) create product in dashboard, (2) fetch `buy_now_url` via API, (3) wire into constants.

## 2026-05-14 — Background Bash task exit code 0 does not mean the command succeeded

When a Bash command runs in the background, the task-completion notification reports the shell's exit code — but if the command was `rsync ... && ssh ...`, a failed SSH handshake mid-pipeline can still exit 0 from the shell while producing only error text in the output file. The pattern that surfaced this: a background rsync showed "completed (exit code 0)" in the notification summary, but the output file contained `Permission denied (publickey)` and `rsync: error: unexpected end of file`. The deployed site was stale but appeared deployed. **Rule:** for any background Bash task involving SSH or network I/O, always read the output file explicitly after the completion notification rather than trusting the exit code alone.

## 2026-05-14 — 1Password SSH agent drops mid-session; concurrent background tasks share the same broken socket

Once the 1Password SSH agent communication fails (`sign_and_send_pubkey: signing failed ... communication with agent failed`), *all subsequent SSH commands in the same shell session fail identically* — including commands that run seconds later. The agent socket (`~/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock`) exists and `ssh-add -l` lists the key, but signing is refused until 1Password is foregrounded and unlocked. The fix is always: bring 1Password to focus, unlock, then retry. There is no shell-level workaround. **Rule:** if an SSH command fails with "communication with agent failed," do not retry in a loop — prompt the user to unlock 1Password first, then issue one clean retry.

## 2026-05-14 — Hostinger email: MX records pointing to Hostinger ≠ mailbox exists

`dig MX unshifty.com` returning `mx1.hostinger.com` only confirms that email *destined for the domain* will arrive at Hostinger's mail servers. It says nothing about whether a mailbox or forwarder has been created. SSH to the account and checking for `~/mail/`, `~/etc/`, or Postfix config returns nothing on shared hosting — mail is managed entirely through hPanel. A domain can have correct MX records and still silently drop all inbound mail if no account or forwarder is configured.

**Rule:** after pointing MX to any provider, immediately create a forwarder or mailbox in their control panel *and send a test email*. Don't treat MX confirmation as delivery confirmation. For Hostinger shared hosting: hPanel → Emails → Forwarders (or Email Accounts) → create + send test. This applies to any new domain setup, not just Unshifty.

## 2026-05-14 — Social media posting via browser automation is the wrong default; explore CLI/API first

Browser automation (Claude-in-Chrome or computer-use) is fragile for social media posting: reddit.com is domain-blocked by the Chrome extension; X's Draft.js editor rejects JS injection and requires OS-level keystroke simulation; character limits interact poorly with Unicode characters typed programmatically. The faster pattern for any future social posting session:

1. **Check for a pre-authed CLI/API first.** X/Twitter: `twurl` or X API v2 with OAuth token. Reddit: PRAW (Python), `rtv` TUI client, or direct `/api/submit` with OAuth2. Buffer/Typefully/Publer offer cross-platform APIs.
2. **If no CLI is configured, write copy to a file and hand off.** Producing paste-ready copy in NEXT.md costs ~30 seconds and is more reliable than any browser path.
3. **Propose one-time CLI setup at session end** so future sessions can post in a single command.

**Open investigation for future session:** survey available social CLIs and APIs that are pre-configured or easy to add to the env-vault, especially for X and Reddit. A one-time OAuth setup unlocks all future announcement sessions.

## 2026-05-14 — X's Draft.js composer rejects all JS-based text injection; use computer `type` only

X's tweet compose box is a Draft.js contenteditable editor that intercepts input through React's synthetic event system. The following approaches all fail silently (text appears to insert but the editor state doesn't register it, so the character counter stays at 0 and Post remains inactive):
- `document.execCommand('insertText', false, text)` — deprecated, ignored by Draft.js
- `el.dispatchEvent(new InputEvent('input', { inputType: 'insertText', data: text }))` — not the event Draft.js listens to
- `el.dispatchEvent(new ClipboardEvent('paste', { clipboardData: dt }))` — DataTransfer paste also rejected
- `navigator.clipboard.writeText(text).then(() => document.execCommand('paste'))` — async timing and focus loss

**The only approach that works:** `mcp__Claude_in_Chrome__computer` with `action: "type"`. This simulates real keyboard events at the OS level, which Draft.js receives and processes correctly. Click the editor first to focus it, then type.

**Rule:** for any React-based rich text editor (X, Notion, Linear, Confluence, etc.), skip JS injection entirely and go straight to the computer `type` tool. The heuristic: if the editor has a character counter that stays at 0 after JS insertion, the framework is intercepting at the input event level and JS won't work.

## 2026-05-14 — reddit.com is blocked by the Claude-in-Chrome extension domain allowlist

Navigating to `reddit.com` (or any `reddit.com/*` URL) via `mcp__Claude_in_Chrome__navigate` returns `"This site is not allowed due to safety restrictions."` There is no workaround within the Chrome extension. For tasks that require posting to Reddit: write the post copy as paste-ready text in a project file (NEXT.md or a draft file), then have the user paste and submit manually. Do not attempt multiple navigation variants — the restriction is at the domain level.

**Rule:** when a social posting task involves Reddit, skip the browser automation attempt entirely. Produce the title + body as a fenced code block in NEXT.md. Costs ~30 seconds to write; saves multiple failed navigation attempts and the context overhead of diagnosing the block.

## 2026-05-11 — Local visual verification needs a non-release build path plus a clean stamp check

Theme work needs the installed-app loop, but a release-oriented build script can be too broad for sandbox approval because signing/notarization and app overwrite all happen in one command. The safer pattern is now in [scripts/build-app.sh](scripts/build-app.sh): default/`--local` builds and installs an unsigned local app only, while `--signed` and `--release` are explicit modes. The script also sets `SWIFTPM_MODULECACHE_OVERRIDE="$ROOT/.build/module-cache"` so SwiftPM does not try to write `/Users/gaston/.cache/clang/ModuleCache` under sandboxed runs, and runs `git update-index -q --refresh` before stamping BuildInfo so clean builds do not carry a stale `-dirty` suffix.

**Rule:** for future macOS visual closeouts, use `./scripts/build-app.sh --local`, open `/Users/gaston/Applications/Unshifty.app`, then verify **Unshifty → About Unshifty** shows the current `main @ <short-hash>` without `-dirty`. Reserve `--signed` and `--release` for distribution checks, not normal design review.

## 2026-05-11 — Theme presets can be correct while persisted user colors still show an old surface

`appearance.themePreset` and the prompter colors are persisted separately. Picking a different theme intentionally resets `appearance.backgroundColor` and `appearance.textColor` to that preset's prompter defaults, but a user override can outlive a later code change to the same selected preset. That happened with Candy Blush: `appearance.themePreset = candy_blush` was active, but `appearance.backgroundColor` still held an older custom dark color, so the installed app looked wrong until the theme was switched away and back.

**Rule:** when visually verifying a changed preset on an existing local profile, inspect or reset the persisted surface. The UI-safe reset is: switch to another theme, then switch back to the target preset. The direct diagnostic is `defaults read com.gaston.unshifty appearance.themePreset` plus `defaults read com.gaston.unshifty appearance.backgroundColor`.

## 2026-05-09 — A specific design-handoff doc format produces low-friction one-shot implementation

The now-removed Anchor Chrome Buttons handoff was implemented end-to-end in one session — 12 punch-list items + 1 follow-up landed across 5 source files without rework. The doc's structure was load-bearing for that outcome. The recurring elements that earned their place:

- **Inventory table** with file:line references for every existing element being modified ([EdgeChromeOverlay.swift:112](Sources/Unshifty/EdgeChromeOverlay.swift), `Mirror H`, `-150°`, etc.). No grep round-trips needed.
- **Cross-cutting issues** as a separate section before per-element decisions, so the *why* preceded the *what*.
- **Per-button decisions** with explicit verdicts (`Keep`, `Demote`, `Move off orbit`) and one-paragraph rationale each — easy to scan and easy to challenge in isolation.
- **Punch list ordered by dependency**, smallest first, with effort estimates per item (`~20 min`, `~2 h`). This let the implementer ship in ~5 logical commits without juggling a 12-item dependency graph.
- **"What we explicitly chose not to do"** section. Called out non-goals (don't redesign the keycap, don't touch the play hero, don't add new tones) — this prevented scope creep more than any positive instruction did.
- **Acceptance criteria** as testable bullets, not vibes. ("The orbit shows at most 6 controls", "Sizing uses three values only: 44, 48, transport pair").
- **Deviation-friendly tone.** The doc was specific enough that the one place it conflicted with project intent (suggesting Settings → Anchor mirror toggles, vs. `PreferencesSheet.swift:5`'s explicit "anchor owns mirror" rule) was easy to spot, push back on, and document the deviation.

**Rule:** for redesigns of an existing surface that already has working code, brief the agent with this shape, not a free-form description. Time to write: probably 1–2 hours. Time saved on implementation: ≈ 7 hours of guesswork compressed into one no-rework session. Use as a template when the surface is large enough that a casual prompt would lose details.

## 2026-05-09 — The Anchor surface owns its own controls; Settings is reserved for system integrations only

[Sources/Unshifty/PreferencesSheet.swift:5](Sources/Unshifty/PreferencesSheet.swift) opens with a docstring that pins down the home for every kind of control: *"Minimal Cmd+, preferences. Only houses system integrations that genuinely don't have a natural direct-manipulation home — the anchor itself owns everything else (color, fade, alignment, mirror, anchor size, speed, etc.)."* Settings/`PreferencesSheet` is therefore reserved for: global hotkeys, menu bar item, game-controller support. Anything that affects how the anchor looks or plays back belongs on the anchor itself — either on the orbit chrome ([EdgeChromeOverlay.swift](Sources/Unshifty/EdgeChromeOverlay.swift)) or in the right-click menu ([AnchorContextMenu.swift](Sources/Unshifty/AnchorContextMenu.swift)).

**Rule:** when adding a new anchor-affecting toggle, the question is *"chrome or context menu?"* — Settings is not a third option. The Anchor Chrome Buttons handoff suggested duplicating Mirror H/V into Settings → Anchor; we declined precisely because of this rule. If the Settings vs. anchor split ever needs to change, it's a deliberate architectural decision, not a "while I'm here" addition.

## 2026-05-08 — Per-checkout `dist/<App>.app` bundles become indistinguishable; install canonically and stamp the binary

With multiple worktrees (this session had 7 listed by `git worktree list`), each checkout produces its own gitignored `dist/Unshifty.app`. Nothing on screen distinguishes a fresh build from a 24-hour-old one, so the user's Dock launcher kept opening a stale binary while we thought we were testing the fix. Two changes solve it:

1. **Canonical install path.** Every `./scripts/build-app.sh` ends with `osascript -e 'tell application "Unshifty" to quit'` then `ditto dist/Unshifty.app ~/Applications/Unshifty.app`. The Dock launcher points at `~/Applications/Unshifty.app`, never at any per-checkout `dist/`. Regardless of which worktree builds, the launcher always opens the latest output.
2. **Self-identifying binary.** `Sources/Unshifty/BuildInfo.swift` is checked in with a `version = "dev"` placeholder. The build script overwrites it with `<branch> @ <shorthash>(-dirty) (<timestamp>)` before `swift build`, then restores the placeholder via an `EXIT` trap so `git status` and `swift run` stay clean. `TeleprompterCommands` replaces `.appInfo` with an About item that surfaces `BuildInfo.version`. To verify a running build: Unshifty → About Unshifty.

**Rule:** any multi-worktree macOS Swift project should ship these two together — canonical install path plus stamped About panel — before the first time you launch the wrong binary by accident. Cost ≈ 20 minutes of build-script work; saving is hours of "wait, did my fix not take?" Pattern lives in [scripts/build-app.sh](scripts/build-app.sh) (the `BUILD_INFO_PATH`, `restore_build_info`, and `INSTALL_PATH` blocks) and [Sources/Unshifty/TeleprompterCommands.swift](Sources/Unshifty/TeleprompterCommands.swift) (the `CommandGroup(replacing: .appInfo)` block).

## 2026-05-08 — `CommandMenu("Window")` collides with SwiftUI's auto-Window menu — use `CommandGroup(after: .windowArrangement)`

[TeleprompterCommands.swift](Sources/Unshifty/TeleprompterCommands.swift) used `CommandMenu("Window")` to add a "Move to Display" submenu. SwiftUI also auto-generates a Window menu, so the menu bar rendered "Window | Window" — two adjacent top-level menus with the same name. Rule: never use `CommandMenu` with the name of a system-default menu (`File`, `Edit`, `View`, `Window`, `Help`). Inject into the existing one via `CommandGroup(after: .windowArrangement)` (or `.appInfo`, `.newItem`, etc.). Verifying: scan the menu bar after a build — duplicate top-level menu names are always a bug.

## 2026-05-05 — Default Anchor viewport geometry is 90% start, 30% end, measured/wrapped height

The current default script-viewer behavior is the visually approved Anchor geometry: reset/rewind places the first visible script line's top edge at 90% of Anchor height from the top, so the script starts with its nose 10% inside the Anchor; end-of-playback stops when the script bottom reaches 30% of Anchor height from the top, with no extra trailing line allowance. Maximum scroll must use the larger of live SwiftUI measurement and deterministic wrapped-height fallback so long scripts do not clamp early. If the user asks to "reset script viewer to default," restore this exact contract, then update `docs/VIEWPORT_GEOMETRY.md`, `AppearanceTests`, and rebuild `dist/Unshifty.app`. Fade is separate: keep `LensTextFadeMask` visual-only and do not bake fade math into scroll offsets.

## 2026-05-02 — Pre-launch is the cheap window for product and feature renames

The app was renamed from LookLens Teleprompter to Unshifty before public release, and the resizable reading-circle feature was renamed from Lens to Anchor. Because there are no external users yet, the codebase can take a clean break: package/module paths, bundle identifiers, file names, UserDefaults feature keys, scripts, icons, docs, and support-folder names can all move together without migration shims. Rule: do this kind of rename before launch; after launch, the same change becomes compatibility work.

## 2026-04-30 — `.offset()` shifts rendering but not hit-testing; use `.position()` when gestures must follow

When `anchorResizeHandle` was placed with `.offset(x: r*0.72, y: r*0.72)`, the diagonal handle was visible in the bottom-right of the anchor but its drag gesture never fired. SwiftUI's `.offset()` is a render-time transform — the layout and hit-test region stay at the original (top-left) layout position. Switching to `.position(x:, y:)` moves both the visual and the hit region. Rule: any view with a gesture that's been visually relocated must use `.position()` (or be physically laid out where you want it via a GeometryReader/spacer pattern), not `.offset()`. See `anchorSetupHandle` in [TeleprompterViewport.swift](Sources/Unshifty/TeleprompterViewport.swift).

## 2026-04-30 — `DragGesture` coordinate space defaults to `.local` and oscillates if the parent resizes mid-gesture

The anchor resize gesture computed `value.translation` while the parent ZStack was simultaneously growing/shrinking. Because the default `.local` coord space is anchored to the parent's frame, every resize re-mapped the start point, and the translation oscillated frame-to-frame — the anchor jittered and the red ring appeared to double-render. Fix: `DragGesture(minimumDistance: 1, coordinateSpace: .global)`. Rule: any drag gesture that *causes* the parent to resize must use `.global` (or a stable named coordinate space that does not move). See `anchorCircleDragResizeGesture`.

## 2026-04-30 — `estimatedLineHeight × lineCount` lies whenever paragraphs can wrap

`Appearance.totalContentHeight()` walks rendered lines and sums `estimatedLineHeight` per line. That estimate ignores text wrapping — a long paragraph counts as one line. For the teleprompter, the actual rendered height can be 30–50% larger than the estimate, which made the "max scroll" stop at ~80% of the real content. Fix: measure actual rendered size with `GeometryReader` + `PreferenceKey` (see `ScriptContentHeightKey`) and feed it into `maximumReadableOffset(measuredTotalHeight:)`. Rule: never trust line-count × per-line height estimates for any container that can wrap. Always measure when accuracy matters; use estimates only as a fallback before measurement arrives.

## 2026-04-30 — `.background(GeometryReader)` on a nested child can return 0; attach to the outermost natural-size view

Initial measurement attempt put `.background(GeometryReader { proxy in ... preference })` on the `MarkdownScriptView` directly. The preference always reported 0. Moving the same `.background` to the OUTER `VStack` (which had `.fixedSize(horizontal: false, vertical: true)`) returned the correct height; we then subtract the known leading-spacer height to get script-only size. Rule: for size measurement, attach `.background(GeometryReader)` to the topmost view that genuinely sizes itself to its content (post-`.fixedSize` if applicable). Inner backgrounds inside flexible containers often see proposed size 0.

## 2026-04-30 — `ZStack(alignment: .top)` with overflowing children doesn't reliably anchor against an outer `.frame()`

The script scroller initially used `ZStack(alignment: .top) { MarkdownScriptView() }.frame(width:height:).clipped()`. The MarkdownScriptView's intrinsic height was much taller than the anchor, and SwiftUI did NOT anchor it to the ZStack top — visible rendering started somewhere in the middle of the script. Fix: use a `VStack(spacing: 0)` with a leading `Color.clear.frame(height: spacerHeight)`, then a final `.frame(...alignment: .top).clipped()`. The explicit spacer makes the layout deterministic and removes the geometry guesswork. Rule: when you need a tall child anchored at the top of a smaller frame, prefer "leading spacer + VStack" over "ZStack(alignment: .top) + overflow". See `ScriptScroller`.

## 2026-04-30 — On-screen diagnostic overlay > guessing from screenshots

When the rewind/end-of-script bug resisted reasoning, adding a small yellow `geometryDebugReadout` view that prints `offset`, `reset`, `half-anchor`, `max`, `est`, `meas`, `anchorH`, `locked Y/N` directly on the anchor turned several sessions of guesswork into one-screenshot diagnoses. The PreferenceKey-zero issue, the persisted-lock issue, and the wrap-vs-estimate gap each became obvious within seconds of seeing the readout. Rule: for any visual/geometry bug where the user is the only one running the app, ship a temporary on-screen readout of the load-bearing values *before* iterating on hypotheses. Gate it behind a build flag if shipping to users. The pattern is in [TeleprompterViewport.swift](Sources/Unshifty/TeleprompterViewport.swift) `geometryDebugReadout`.

## 2026-04-30 — Sibling DragGestures with `.simultaneousGesture` lose; use `.highPriorityGesture`

Two views in the anchor needed `DragGesture`: the script body's `textScrubGesture` (drag-to-scrub playback) and the resize handle's `anchorCircleDragResizeGesture`. Both were attached via `.simultaneousGesture`. Result: the script's gesture won every time, and the resize handle never fired. Switching the resize handle to `.highPriorityGesture` made it preempt. Rule: when two views in a ZStack carry the *same gesture type* (e.g. both `DragGesture`), `.simultaneousGesture` is ambiguous; the topmost in z-order does NOT automatically win. Use `.highPriorityGesture` on the one that should preempt. Different gesture types (Drag vs Magnify) coexist fine via `.simultaneousGesture`; same types do not.

## 2026-04-30 — `Color.clear` (the View) is hit-testable with `.contentShape`; `Circle().fill(Color.clear)` is not (reliably)

For an invisible pinch hit region covering the anchor interior, `Circle().fill(Color.clear).contentShape(Circle()).highPriorityGesture(...)` did not receive pinches. Switching to `Color.clear.contentShape(Circle()).highPriorityGesture(...)` did. The `Color` view is treated as opaque-for-hit-testing by SwiftUI even at clear opacity, while `.fill(Color.clear)` on a Shape skips hit testing. Rule: prefer `Color.clear` + `.contentShape` for invisible hit regions. Don't go through `Shape.fill(Color.clear)` for the same purpose.

## 2026-04-30 — Persisted lock state silently no-op'd gestures with no visible feedback

`anchor.anchorLocked` was persisted across sessions and gated three resize entry points (`resizeAnchor`, `anchorCircleDragResizeGesture`, `anchorCirclePinchResizeGesture`) via `guard !anchorLocked else { return }`. From a previous session the user had toggled lock on; on relaunch the lock was still true; resize gestures fired their handlers but did nothing. No visual feedback — the gesture appeared "broken." Took several iterations (high-priority gestures, position vs offset, coord space) before adding `locked Y/N` to the diagnostic overlay surfaced the real cause. Rule: a silent guard inside a gesture handler is a debugging trap. Either (a) hoist the guard so the gesture isn't attached at all when blocked, or (b) provide visible feedback when the gesture is no-op'd. Resize is now ungated by lock; lock remains as the orbital toggle but only applies to other interactions.

## 2026-04-30 — Layered fade overlays make "where is the anchor edge?" ambiguous

The original implementation stacked: rectangular ScriptScroller + linear-gradient `fadeMask` + bg-color-tinted `fadeOverlay` Circle (1.1× anchor) + red HUD ring. Users (and Claude) confused "top of the anchor" between the square edge, the readable-zone start, the visible-circle top, and the HUD ring. Progress-bar bugs were partly geometric ambiguity, not arithmetic. Collapsing to a single `.clipShape(Circle())` + simple linear-gradient mask + ring as `.overlay { Circle().stroke }` made "the top" mean exactly one thing. Rule: when multiple visual layers each define their own "edge," collapse them into one geometric source of truth before chasing positional bugs. Estimate the savings: ~150 lines and an entire bug class disappeared.

## 2026-04-30 — Fade affordances should belong to the anchor, not the text box

The first colored fade implementation used a red rectangular overlay over the text viewport. In screenshots it read as a solid red block, fought the circular anchor, and reduced script readability. Durable rule: keep the readability behavior as the existing alpha mask, but make any visible fade affordance anchor-shaped and subtle. The current implementation draws the tint as a circle matching `circleHUDScale`, uses `appearance.backgroundColor` rather than red, keeps the center transparent, and temporarily raises opacity only while dragging fade bands via `Appearance.fadePreviewActive`.

## 2026-04-30 — Compact anchor controls need stable hit targets, not hover sliders

Small anchor sizes made corner clusters, hover-reveal sliders, and bottom transport controls collide. The more reliable pattern is: top-level toggles orbit the outer circle, WPM and font size use always-visible stepper icons, and playback controls sit in one centered row below those chips. Avoid hover sliders on the anchor surface for frequently adjusted controls; they expand unpredictably and make nearby hit targets fiddly.

## 2026-04-30 — Direct manipulation must respect physical input constraints

A 1:1 drag-on-text scrub gesture (cursor pulls content) is the most "Steve Jobs" gesture in theory but **fails on long scripts** because the cursor can't move beyond the window. Lesson: every direct-manipulation gesture needs a paired alternative for content larger than the input surface. Specifically:

- Plain trackpad scroll → the natural Mac gesture for traversing long documents; pair this with any direct drag gesture
- Edge band as proportional scrub bar → maps band height to total content length
- Keep 1:1 drag for fine adjustments only

Bug surfaced after Phase 5 shipped; user reported "can't reach the top of long scripts." Fixed in `83819d4` by adding plain scroll → scrub and scaling the left edge band proportionally. The plan's earlier pushback ("don't steal trackpad scroll for speed") was vindicated — scroll belongs to position, Cmd+scroll to speed.

## 2026-04-30 — Reset/anchor math must subtract fade depth

The reset offset originally placed the first line flush with the bottom of the anchor. With `bottomFadeDepth = 0.20`, that put the title's bottom half inside the bottom fade band — half-faded, with empty space above it. User read this as "the script starts mid-way." Lesson: any "anchor" position math (reset, end-of-script, jump-to-heading) must add `fadeEnabled ? bottomFadeDepth × anchorHeight : 0` so content lands **above** the fade. Fixed in `7b9997f` ([Appearance.swift](Sources/Unshifty/Appearance.swift) `resetAnchorOffset`), with `onChange(of: appearance.fadeEnabled)` and `onChange(of: appearance.bottomFadeDepth)` watchers in [TeleprompterViewport.swift](Sources/Unshifty/TeleprompterViewport.swift) so the anchor recomputes when fade changes.

## 2026-04-30 — Phased irreversible changes ship last, never first

Five-phase rework (`tribal-ux` branch). Phase 4 deleted `ControlOverlay.swift` (~474 lines) — the irreversible step. Phases 1–3 were strictly additive: the new `EdgeChromeOverlay` and `AnchorContextMenu` lived alongside the old panel. Every phase ended with a working build, so a partial rollback at any point would still leave a usable app. Lesson: when reworking large surfaces, additive-then-destructive ordering preserves rollback options through most of the work. The same pattern applies to schema migrations, API rewrites, etc.

## 2026-04-30 — SwiftUI gesture priority rules for nested + sibling views

Resolving multiple gestures on the anchor (double-click → edit, drag → scrub, pinch on text → font, pinch on ring → anchor resize, edge band drags) without a SwiftUI gesture-arena fight:

- **Sibling views** in a `ZStack` compete by hit-testing — topmost view at the click point wins. Use `.contentShape(Circle())` or `.contentShape(Rectangle())` to gate hit-testing to specific zones
- **`.simultaneousGesture`** lets a child view's gesture coexist with parent's (parent's gestures still fire)
- **`DragGesture(minimumDistance: 10+)`** does not preempt `SpatialTapGesture(count: 2)` on the same view — the threshold leaves room for a tap to register
- **Different gesture types** (Magnify, Drag, Tap) on the same view via `.simultaneousGesture` chain coexist because they consume different inputs (multi-touch vs movement vs press)

The anchor HUD ring's `Circle().contentShape(Circle())` was the keystone — it lets a pinch on the ring resize the anchor and a pinch on the text rectangle outside the ring resize the font, with no explicit conditional logic.

## 2026-04-30 — `Settings` scene is the canonical macOS Cmd+, hookup

For preferences sheets on macOS 13+, declaring a `Settings { ... }` scene in the App body wires `Cmd+,` to it automatically and uses standard window chrome (close button, no Done button needed). Don't roll a custom `.sheet` binding for this — the system one composes with `.environmentObject` chains correctly and behaves like every other Mac app's preferences. Used in [UnshiftyApp.swift](Sources/Unshifty/UnshiftyApp.swift) for the 3-toggle preferences.

## 2026-04-30 — Tribesman test does NOT apply to set-once tertiary settings

Steve-Jobs framing: "even a tribesman would get it." Forcing this bar onto **every** setting produces invisible panels — long-press background for color picker, double-tap-and-hold for font weight, swipe-up for alignment, etc. Each invented gesture needs to be discovered, then memorized. That's a hidden panel in disguise. Lesson: apply tribesman test to **primary (constant)** and **secondary (per-session)** controls only. **Tertiary (set-once)** controls belong in OS-standard surfaces (right-click contextual menu on macOS, Cmd+, preferences for system integrations). The right-click menu in [AnchorContextMenu.swift](Sources/Unshifty/AnchorContextMenu.swift) covers ~12 settings cheaply with zero discovery problem.
