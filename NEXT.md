# Next — Unshifty

**Build the empty-state hero so a brand-new user (no scripts) lands on something usable, not a black void.**

**Intelligence:** Medium
**Effort:** Medium
**Best-fit agent:** Claude Code — needs UX judgment, copy, and a coordinated change across `ContentView`, `ScriptLibrary`, and `FirstRunCoachmarks`.

## Why
A new user opens Unshifty and currently sees a fullscreen black window with a faint anchor outline and no instructions. The dense 7-item coachmark modal fires before the user has any script to try the hints on, and the chrome controls don't appear until the cursor enters the anchor. With no scripts in `library.scripts`, there's no way to discover `⌘N` / `⌘O` from the hero — they have to find the menu bar or read the README. This is the single biggest barrier to first-launch usability and it gates the rest of the planned UX polish (chrome discoverability, coachmark trim, demo script auto-create).

## How to start
- Work from `/Users/gaston/Projects/unshifty-app`. Branch off `main`.
- Read `Sources/Unshifty/ContentView.swift`, `Sources/Unshifty/ScriptLibrary.swift`, and `Sources/Unshifty/FirstRunCoachmarks.swift` to ground the change. The empty-branch lives at `ContentView.swift:25-48` (where the anchor is rendered without a script).
- Render an empty-state card inside the anchor when `library.scripts.isEmpty` with three actions: "New Script · ⌘N" (calls `library.createScript()`), "Open Markdown… · ⌘O" (calls the existing import handler), and "Try a Demo Script" (creates a small built-in demo). Use SwiftUI buttons with subtle, anchor-tone styling.
- Auto-create a single demo script on the **very first** launch only (e.g. once `coachmark.shown.v1` is unset AND `library.scripts.isEmpty`); never auto-recreate on subsequent empties — the README explicitly documents this behavior.
- Trim `FirstRunCoachmarks` to ≤3 hints (Space = play/pause, double-click to edit, right-click for everything else) and move the rest behind the existing hints `?` button on the chrome.

## Done when
- Launching with no scripts shows a labeled empty-state inside the anchor with three working actions; pressing each one reaches the expected outcome (new editable script / file picker / demo loaded).
- A genuine first-ever launch (no `coachmark.shown.v1`) auto-creates a demo script and the new short coachmark overlay; second launches with empty library show only the empty-state card.
- `swift test` still passes (65 tests, 0 failures); built app from `./scripts/build-app.sh` opens cleanly with no missing resources and About still shows a stamped version string.

## Cold-start brief (paste verbatim to begin)

```
Build the empty-state hero so a new user (no scripts) lands on something usable instead of a black void.

Intelligence: Medium
Effort: Medium
Best-fit agent: Claude Code — UX judgment, copy choices, and coordinated edits across ContentView, ScriptLibrary, and FirstRunCoachmarks make this a judgment task, not mechanical execution.

Context:
- Repo: /Users/gaston/Projects/unshifty-app
- Worktree: clean on main at 21d64b0; single worktree (no .claude/worktrees/ or .codex/worktrees/ entries for this repo). Run `git status --short` and `./scripts/prune-worktrees.sh` before editing; if either flags anything, resolve first.
- Relevant prior state: Window-menu duplicate is fixed. About panel surfaces `BuildInfo.version` (branch @ shorthash + timestamp). Canonical install lives at ~/Applications/Unshifty.app — point your Dock launcher there. Anchor geometry verified per docs/VIEWPORT_GEOMETRY.md. Rebuild via `./scripts/build-app.sh` before testing — About should show `main @ <new-shorthash>` after rebuild; if it shows `dev`, you launched a stale or unstamped binary (see LEARNINGS 2026-05-08).
- Current blocker: With `library.scripts.isEmpty`, ContentView.swift renders the anchor over a black background with no copy and no actions. New users have no way to discover ⌘N / ⌘O / drop-import without leaving the hero.
- References: STATUS.md, NEXT.md, LEARNINGS.md (2026-05-08 entries on stale binaries and Window menu collisions), Sources/Unshifty/ContentView.swift, Sources/Unshifty/ScriptLibrary.swift, Sources/Unshifty/FirstRunCoachmarks.swift, README.md.

Task:
1. Read ContentView.swift, ScriptLibrary.swift, and FirstRunCoachmarks.swift to map the current empty/first-run flow.
2. Run `git status --short` and `./scripts/prune-worktrees.sh`; resolve anything flagged before editing.
3. Render an empty-state card inside the anchor when `library.scripts.isEmpty`: actions for "New Script · ⌘N" (`library.createScript()`), "Open Markdown… · ⌘O" (existing import handler), and "Try a Demo Script" (load a small built-in markdown demo).
4. On the very first launch only (no `coachmark.shown.v1` AND `library.scripts.isEmpty`), auto-create a demo script so coachmark gestures have content to act on. Never auto-recreate on subsequent empties — README documents this.
5. Trim FirstRunCoachmarks to ≤3 essential hints (Space, double-click to edit, right-click for everything else) and move the rest behind the chrome's existing hints button.
6. Verify: `swift test` (expect 65 passing), `./scripts/build-app.sh`, launch ~/Applications/Unshifty.app, confirm empty-state actions all work and About shows the new branch's stamp.

Acceptance criteria:
- Launching with empty library shows a labeled empty-state inside the anchor; each of the three buttons reaches its expected outcome.
- Genuine first-ever launch auto-creates the demo script and shows the trimmed coachmark overlay; subsequent empty-library launches show only the empty-state card.
- `swift test` passes (65 tests, 0 failures); built app opens cleanly with no missing resources.

Constraints:
- Do not change Anchor geometry, scroll/rewind math, fade/optic layers, or persistence paths — those are verified.
- Prefer existing patterns: `ScriptLibrary.createScript()`, the existing drop/import handler, and `Image(systemName:)` icons (no custom asset swap in this task).
- Keep changes scoped to ContentView, ScriptLibrary, FirstRunCoachmarks (and a tiny demo-script constant). No refactors beyond what the task needs.
- Do not commit or merge without confirmation.
```
