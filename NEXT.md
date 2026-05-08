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
