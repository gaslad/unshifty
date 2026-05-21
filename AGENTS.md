# AGENTS.md — Unshifty

<!-- CANONICAL ZONE — orchestrator-managed. Sections above the divider may be
     added or updated by agents-md-orchestrator. Never removed automatically. -->

## Startup

Read this file fully before any work. Then:

1. Read `STATUS.md` for current repo state.
2. Read `NEXT.md` for the one queued task or the instruction to wait for a fresh brief.
3. Run `git status --short` to detect a dirty worktree.
4. If the worktree is dirty before you start, invoke `repo-clean-workflow`
   from `/Users/gaston/Projects/Skills/repo-clean-workflow/SKILL.md` before
   editing. Treat existing uncommitted work as user-owned.
5. Load only the Tier 2 files that match the task domain below.

Do not begin coding, writing, or editing until startup is complete.

## Always-Load Docs

| File | Purpose |
|---|---|
| `AGENTS.md` | Operating rules for this repo |
| `STATUS.md` | Current repo state, recent changes, known blockers |
| `NEXT.md` | Exactly one next task, or an explicit wait-for-brief state |

## Load by Domain

Load these only when the task touches the area:

| Task involves… | Load |
|---|---|
| Product behavior or usage | `README.md`, relevant files in `Sources/Unshifty/` |
| Visual design, themes, colors, typography, motion, or component styling | `DESIGN.md`, `brand/themes/*.yaml`, `Sources/Unshifty/Theme*.swift`, relevant UI files |
| Anchor viewport geometry, scrolling, fade, warp, or optic effects | `docs/VIEWPORT_GEOMETRY.md`, `Sources/Unshifty/Appearance.swift`, `Sources/Unshifty/TeleprompterViewport.swift`, related tests |
| Script library, editor, import/export, Markdown rendering | `Sources/Unshifty/ScriptLibrary.swift`, `Sources/Unshifty/ScriptEditorView.swift`, `Sources/Unshifty/MarkdownRenderer.swift`, related tests |
| Menus, shortcuts, hotkeys, remotes, menu bar, or windows | `Sources/Unshifty/TeleprompterCommands.swift`, `GlobalHotkeys.swift`, `RemoteControl.swift`, `MenuBarController.swift`, `WindowConfigurator.swift` |
| Packaging, signing, icons, release bundle, or app identity | `README.md`, `scripts/build-app.sh`, `scripts/generate-icons.sh`, `Resources/Info.plist`, `Resources/Unshifty.entitlements`, `Sources/Unshifty/BuildInfo.swift` |
| Live download delivery, DMG URLs, Hostinger/browser challenge drift, or release artifact routing | `docs/DOWNLOAD_DELIVERY.md`, `README.md`, relevant marketing/deploy notes |
| Licensing, trial, paywall, or LemonSqueezy integration | `docs/LICENSE_GATE.md`, `Sources/Unshifty/LicenseManager.swift`, `Sources/Unshifty/LicenseGateView.swift` |
| Repo state, handoff, or queued work | `STATUS.md`, `NEXT.md`, `_ACTIVITY.log`, `LEARNINGS.md` |

## Skills

Reusable user skills live at `/Users/gaston/Projects/Skills/`. Read directly
from that canonical directory to look up skill names and contracts; cached
registries may be stale.

Invoke a skill when the task matches its trigger. Never invoke a skill
speculatively.

Use `repo-clean-workflow` automatically when `git status --short` shows
uncommitted or untracked files before a task starts. It checkpoints dirty work
before cleanup and starts new work from a clean branch.

Do not copy skill files into this repo. Do not create project-local skill
mirrors.

## Workflow Rules

- One task per session. Complete it or hand it off; do not widen scope because
  adjacent cleanup is visible.
- One clarifying question rule: if intent is risky or ambiguous, ask one
  question, wait for the answer, then proceed. Do not ask multiple questions at
  once.
- Keep changes focused and conservative; Unshifty is visual and pre-launch.
- Do not launch GUI apps or interact with live app windows unless explicitly
  asked, or as a side effect of running `./scripts/build-app.sh`.
- Before chaining a second task, label it with Intelligence (Low/Medium/High)
  and Effort (Low/Medium/High). Auto-chain only if both are Low.
- When the user says to park, backlog, or save work for later, do not put it in
  `NEXT.md` unless it is the one next task. Use a backlog or ask where to store
  it if no backlog file exists.

## Repo Hygiene

- Handoff state lives in `STATUS.md` and `NEXT.md` only. Do not create
  `HANDOFF.md`, `CONTINUE.md`, `SESSION.md`, or similar files.
- `NEXT.md` owns exactly one task. Roadmaps, backlogs, and discussion docs own
  broader queues.
- Start coding sessions from a clean worktree. If dirty at startup, run
  `repo-clean-workflow` before editing.
- Treat existing uncommitted work as user-owned. Never revert or overwrite it
  unless explicitly instructed.
- Keep root files intentional. New root files require justification.
- Retire worktrees same-session once their branch is merged. Run
  `./scripts/prune-worktrees.sh` dry-run first, then `--apply` only for
  worktrees classified `SAFE`.

## Session-close protocol

At the end of every session, in order:

1. Re-read `STATUS.md`, `NEXT.md`, and `git status --short`.
2. Update `STATUS.md` to reflect what changed and any remaining blockers.
3. Rewrite `NEXT.md` with exactly one next task, including Intelligence and
   Effort labels, or explicitly state that no implementation task is queued.
4. Append a concise entry to `_ACTIVITY.log` when repo state materially changes.
5. Confirm validation performed and list every file updated.
6. End clean: if work happened on a task branch and needs to be visible in the
   installed app, fast-forward or merge it to `main` before the visual build;
   run the required validation/build/open loop; verify the About build string
   when visual review matters; finish with `git status --short` empty.

## Validation

- Run `swift test` for non-GUI validation.
- Run `swift test --filter ThemeTests` when changing themes, palettes,
  `DESIGN.md`, `brand/themes/*.yaml`, or `ThemePresets.swift`.
- After theme, palette, or visual design changes pass tests, make sure the
  change is on `main`, run
  `./scripts/build-app.sh` and launch the installed
  `~/Applications/Unshifty.app` so the human can review the change immediately.
  This is the default visual-review closeout for palette work.
- Run `./scripts/build-app.sh` when changing bundle resources, scripts, signing,
  icons, packaging, `Info.plist`, entitlements, or `BuildInfo` behavior.
- Use manual visual QA for Anchor geometry, window behavior, and other
  SwiftUI/AppKit rendering changes.
- Verify which build is running by opening **Unshifty → About Unshifty**. The
  About panel shows `branch @ shorthash (timestamp)` with a `-dirty` suffix
  when uncommitted changes were in the build. If it shows `dev`, rebuild via
  `./scripts/build-app.sh` before drawing conclusions from the running app.

## Collaboration Principles

1. **Goal-driven execution** — restate success criteria before acting; prefer
   verification loops over assumption chains.
2. **Don't assume** — verify by reading code, not training priors; reality beats
   memory.
3. **Don't hide confusion** — surface uncertainty early; silent "figure it out"
   is expensive.
4. **Surface tradeoffs** — present real alternatives with reasoning; the human
   picks.

## Project-specific extensions
<!-- Sections below this line are project-owned. Orchestrator preserves them
     verbatim, never reorders, never auto-edits. Local patterns that look
     reusable are surfaced as harvest_candidates in review output. -->

## Project

Unshifty is an active pre-launch native macOS teleprompter built with SwiftPM,
SwiftUI, and AppKit.

## Visual Design Standard

Treat `DESIGN.md` as the source of truth for visual design work: color tokens,
theme presets, typography, spacing, motion, component styling, and platform
visual guidance.

Do not introduce new visual values or palette changes without updating
`DESIGN.md`, `brand/themes/*.yaml`, `Sources/Unshifty/ThemePresets.swift`, and
the relevant tests together.

Per-anchor color overrides in `AnchorContextMenu` are user overrides, not theme
tokens.

## Anchor Geometry Standard

Treat `docs/VIEWPORT_GEOMETRY.md` as an active engineering standard, not a
handoff. Anchor geometry has regressed before when viewport math, measurement,
fade, and visual effects were mixed together.

Do not change Anchor scroll geometry without updating `AppearanceTests` and
performing manual visual QA against a built app.

## Build And GUI Boundaries

Do not launch GUI apps or interact with live app windows unless explicitly
asked, as part of the default theme/palette visual-review closeout, or as a side
effect of running `./scripts/build-app.sh`. The build script quits any running
Unshifty instance and installs the bundle to `~/Applications/Unshifty.app`.

If signing hangs on timestamp/keychain access during validation, rerun
`./scripts/build-app.sh` with `DEVELOPER_ID_APPLICATION` and
`NOTARYTOOL_PROFILE` unset to validate unsigned local packaging, and report that
the signed path was not validated.

## Licensing System

**Bundle ID:** `com.gaston.unshifty` — use this in all `defaults` commands and UserDefaults debugging. Do not confuse with historical `com.awaken-studios.Unshifty`.

**Trial model:** 3-day clock starts on the first `togglePlayback()` call (first actual read session, not first launch). Start date stored under key `license.trialStartDate` in UserDefaults. No start date = trial not yet started = full access. Once expired and no valid license key is stored, `LicenseGateView` overlays ContentView and blocks all interaction.

**License key storage:** validated key written to `license.key` in UserDefaults via `Persistence.write`. Checked at `LicenseManager.init()` — app is unlocked immediately on next launch with no network call.

**Activation API:** `POST https://api.lemonsqueezy.com/v1/licenses/activate` — no auth header; `license_key` + `instance_name` in JSON body. Response: `{ "activated": true/false, ... }`.

**LemonSqueezy product:** store ID `375001` at `unshifty.lemonsqueezy.com`, live product ID `1074691`. Checkout URL: `https://unshifty.lemonsqueezy.com/checkout/buy/71a4afdc-212f-492b-9562-59dfb93c05e0`. License key generation must be **ON** in the product settings or buyers won't receive a key.

**Testing the gate locally:**

```bash
# Simulate an expired trial (relaunch app after running this)
defaults write com.gaston.unshifty license.trialStartDate -date "2026-05-01T00:00:00Z"

# Reset to fresh trial (no start date = trial not yet started)
defaults delete com.gaston.unshifty license.trialStartDate

# Clear a stored license key (to re-test activation)
defaults delete com.gaston.unshifty license.key

# Inspect current state
defaults read com.gaston.unshifty
```

Always relaunch the app after writing to UserDefaults — `LicenseManager` reads state at `init()`.

## Worktree Retirement

Run `./scripts/prune-worktrees.sh` in dry-run mode before applying any worktree
cleanup. Only remove worktrees classified `SAFE`. WIP and UNMERGED worktrees are
left for human review.
